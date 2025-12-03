# P7 用Verilog搭建MIPS微系统
## 设计要求
设计一个MIPS微系统，支持中断和异常，MIPS处理器为流水线设计  
顶层模块下包含CPU,Bridge(系统桥),Timer0,Timer1四个功能部件  

## CPU增量开发
CPU在P6的基础上进行增量开发，支持`mfc0`,`mtc0`,`syscall`,`eret`的新增指令集，并增加`CP0`协处理器，在硬件上支持异常和中断  

### 现有模块修改
#### ctrl
|新增信号|方向|说明|
|:---:|:---:|:---:|
|rsD|I|为了识别新增指令集中的`mfc0`和`mtc0`指令，将splitter中分出的rs信号传入ctrl单元|
|Cp0Write|O|cp0模块寄存器写入使能（只受mtc0驱动）|
|mfc0|O|mfc0信号|
|syscall|O|syscall信号|
|eret|O|eret信号|
|OverflowEn|O|是否判断ALU计算溢出|
|RI|O|是否是未知指令异常|

### ALU
修改加法和减法组合逻辑，支持判断计算是否溢出，并外接Overflow信号

### 新增模块
为了实现对异常和中断的支持，在M级设计以下两个模块  
之所以放在M级，是因为M级可以防止异常指令修改dm等外设，同时可以保证覆盖所有的异常，让mfc0复用lw的转发阻塞通路  

#### CP0协处理器

|信号|方向|说明|
|:---:|:---:|:---:|
|clk|I|时钟信号|
|reset|I|复位信号|
|Cp0Write|I|CP0寄存器写入使能|
|Cp0Address|I|CP0寄存器写入地址|
|Cp0WriteData|I|CP0寄存器写入数据|
|Cp0ReadData|O|CP0寄存器读出数据|
|victimPC|I|发生异常指令PC|
|BDin|I|是否是延迟槽指令|
|ExcCode|I|内部异常类型码|
|HWInt|I|外部中断类型码|
|EXLReset|I|结束异常处理信号|
|EPCout|O|EPC读出PC地址(最低两位强制为0)|
|Req|O|是否触发异常处理程序|

CP0内部包含三个32位寄存器SR,Cause,EPC  
三个寄存器并非每位都被使用，具体的使用位域如下表，本次提交中要求未实现的位保持置0，因此后续修改的时候不能修改表外其他位  

| 寄存器 | 功能域 | 位域 | 解释 |
| :--- | :--- | :--- | :--- |
| **SR** (State Register) | **IM** (Interrupt Mask) | 15:10 | 分别对应六个外部中断，相应位置 1 表示允许中断，置 0 表示禁止中断。这是一个被动的功能，只能通过 `mtc0` 这个指令修改，通过修改这个功能域，我们可以屏蔽一些中断。 |
| **SR** (State Register) | **EXL** (Exception Level) | 1 | 任何异常发生时置位，这会强制进入核心态（也就是进入异常处理程序）并禁止中断。 |
| **SR** (State Register) | **IE** (Interrupt Enable) | 0 | 全局中断使能，该位置 1 表示允许中断，置 0 表示禁止中断。 |
| **Cause** | **BD** (Branch Delay) | 31 | 当该位置 1 的时候，EPC 指向当前指令的前一条指令（一定为跳转），否则指向当前指令。 |
| **Cause** | **IP** (Interrupt Pending) | 15:10 | 为 6 位待决的中断位，分别对应 6 个外部中断，相应位置 1 表示有中断，置 0 表示无中断，将会每个周期被修改一次，修改的内容来自计时器和外部中断。 |
| **Cause** | **ExcCode** | 6:2 | 异常编码，记录当前发生的是什么异常。 |
| **EPC** | - | - | 记录异常处理结束后需要返回的 PC。 |

判断异常类型方式如下  
外部中断异常`IntReq = (|(HWInt & IM)) & IE & ~EXL`  
内部异常`ExcReq = (ExcCode != 5'd0) & ~EXL`  
总异常信号`Req = IntReq | ExcReq`

在每一个时钟上升沿检测是否有写入CP0寄存器或者异常指令  
写入CP0寄存器仅有可能发生在SR和EPC寄存器，注意写入SR寄存器时，只写入有效位  

当触发异常指令时，首先将EXL位置1，标志进入异常处理程序，不再处理异常（测试数据中没有异常嵌套）
根据外部中断>内部异常的优先级判断，如果是外部中断Cause[6:2]置0，否则传入ExcCode
Cause[31]传入BDin，EPC如果是延迟槽指令传入PC-4，否则传入当前PC

当检测到结束异常处理信号，将EXL置0，标志退出异常处理程序

#### 内部异常判断器
由于CP0设定在M级，需要一个集成模块对所有流水到M级的异常信号进行解码
|信号|来源|说明|
|:---:|:---:|:---:|
|ADELpcM|F|判断是否取指错误|
|OverflowM|E|判断是否alu计算溢出|
|OverflowEnM|D|判断是否是溢出计算类|
|RIM|D|是否是非法指令|
|SyscallM|D|是否是syscall指令|
|MemToRegM|D|是否是Load类指令|
|LoadTypeM|D|判断lw,lb,lh|
|StoreTypeM|D|判断sw,sb,sh|
|aluResultM|E|判断访存类指令是否地址非法|

以下是各种异常类型按优先级从上到下排列
|异常类型|异常条件|ExcCode编码|
|:---:|:---:|:---:|
|AdEL取指异常|pcF[1:0]不为2'b00或pcF超出IM界限|4|
|RI|未知指令|10|
|Ov|计算溢出异常|12|
|AdEL取数异常|lw地址未与4对齐 <br> lh地址未与2对齐 <br> lh,lb地址取为timer寄存器 <br> 计算地址加法溢出 <br> 地址非法|4|
|AdES存数异常|sw地址未与4对齐 <br> sh地址未与2对齐 <br> sh,sb地址存为timer寄存器 <br> 计算地址加法溢出 <br> 地址非法  <br> lw向timer的count寄存器存值|5|
|Syscall|系统调用|8|

该模块生成信号后导入CP0模块，进而检测是否进入异常处理程序  
### CPU主通路修改  
以下为CPU主通路为支持异常和中断做出的全部修改  
#### 接口修改
由于CPU现在不直接连接dm，而连接系统桥，将连接dm接口全部改为系统桥接口，新增宏观pc接口与外部中断信号接口

#### 基础数据通路修改
首先明确，对于一切异常处理程序的跳进(ReqM)和跳出(EretM)，都是在M级进行判断，因此建立一个新信号`flushExc = ReqM | EretM `作为标志，一旦flushExc拉高代表着 程序处理步骤 转换，此时清空IFID,IDEX和EXMEM寄存器，PC寄存器除PC更新外也全部清空  

将所有更新的新控制信号全部向下流水至M级，提供给CP0和内部异常处理器使用  

对于md模块，由于要求当M级出现异常指令时不对md模块做任何修改，因此将`MDStartE`,`HIweE`,`LOweE`全部更新为&(~ReqM)，防止md模块被错误驱动

对于bridge外连线，如果M级出现异常则该指令不应修改任何外设，即当ReqM拉高时CPU_data_byteen应为4'b0000  
 
RegWriteW和readDataW与bridge外连线同理，防止异常指令修改GRF

对于P6已经实现的转发通路，由于异常处理程序和mfc0指令，需要增加两条转发通路  
1.pc更新通路，在不修改npc模块的基础上，检测到ReqM拉高代表进入异常处理，pc更新为32'h0000_4180，检测到EretM代表跳回EPC，否则按正常输出处理  
2.mfc0前递通路，mfc0类似于lw处理，在w前递通路增加一条cp0ReadData

#### 异常信号处理
|层级|说明|要求|
|:---:|:---:|:---:|
|F|AdELpcF取指错误信号|除了取指错误定义，还要求D级指令不能为Eret否则导致死循环|
|F|BDin|当D级为跳转指令，BDF置为1，代表为延迟槽指令|
|D|RI|ctrl译码为未知指令时置1|
|D|OverflowEn|是否为add，addi，sub|
|D|Eret|是否为Eret|
|D|Syscall|是否为Syscall|
|E|Overflow|是否溢出|

特殊说明，课程要求发生取指异常或 RI 异常后视为 nop 直至提交到 CP0，因此在D级检测到取指异常或RI时，在IDEX中清空会影响外设的控制信号，保留异常信号(RI,AdELpc,BD),不清空BD是因为如果 该异常指令为延迟槽指令 且被阻塞时产生中断，那么此时的 nop 没有流水延迟槽标记，那么 EPC 就会被设置错误的值  
同时在ReqM置1时也必须设置IDEX寄存器不清空BDE保证BD向下流水

#### 流水寄存器复位清空分类
由于对于复位信号具有reset>req>stall的优先级，因此对于每一级流水线寄存器，均有复位顺序  
|层级|响应信号|操作|
|:---:|:---:|:---:|
|PC寄存器|reset <br> req <br> stall|复位至32'h0000_3000 <br> 根据req方式跳转 <br> 冻结|
|IFID寄存器|reset <br> req <br> stall|复位 <br> 复位 <br> 冻结|
|IDEX寄存器|reset <br> req <br> stall|复位 <br> 复位 <br> PC和BD继续流水|
|EXMEM寄存器|reset <br> req|复位 <br> 复位|
|MEMWB寄存器|reset|复位|

## 系统桥及计时器
系统桥相当于CPU与外设(DM,CT0,CT1,中断发生器)连接的通道
|信号|方向|说明|
|:---:|:---:|:---:|
|CPU_data_addr|input|CPU 发出的数据访存地址|
|CPU_data_wdata|input|CPU 发出的待写入数据|
|CPU_data_byteen|input|CPU 发出的字节使能信号|
|CPU_data_rdata|output|返回给 CPU 的读取数据（根据地址选择来自 DM、TC0 或 TC1）|
|dm_data_addr|output|发送给数据存储器 (DM) 的访存地址|
|dm_data_wdata|output|发送给 DM 的待写入数据|
|dm_data_byteen|output|发送给 DM 的字节使能信号（仅在地址命中 DM 时有效）|
|dm_data_rdata|input|从 DM 读取到的数据|
|TC0_addr|output|发送给计时器 0 (Timer0) 的寄存器地址索引|
|TC0_we|output|Timer0 的写使能信号（仅在地址命中 TC0 且 CPU 写使能有效时置 1）|
|TC0_Din|output|发送给 Timer0 的待写入数据|
|TC0_Dout|input|从 Timer0 读取到的数据|
|TC1_addr|output|发送给计时器 1 (Timer1) 的寄存器地址索引|
|TC1_we|output|Timer1 的写使能信号（仅在地址命中 TC1 且 CPU 写使能有效时置 1）|
|TC1_Din|output|发送给 Timer1 的待写入数据|
|TC1_Dout|input|从 Timer1 读取到的数据|
|m_int_addr|output|发送给中断发生器的地址（用于中断响应）|
|m_int_byteen|output|发送给中断发生器的字节使能信号（仅在地址命中中断响应区时有效）|

计时器官方已经设计完毕

## 思考题
1、请查阅相关资料，说明鼠标和键盘的输入信号是如何被 CPU 知晓的？
产生硬件中断，通过系统桥访问io寄存器，处理输入后通过eret回到原有指令  

2、请思考为什么我们的 CPU 处理中断异常必须是已经指定好的地址？如果你的 CPU 支持用户自定义入口地址，即处理中断异常的程序由用户提供，其还能提供我们所希望的功能吗？如果可以，请说明这样可能会出现什么问题？否则举例说明。（假设用户提供的中断处理程序合法）
只需要硬编码入口即可，且规范统一；如果提供无效地址，CPU跳转会触发新的异常，会触发CPU死循环  

3、为何与外设通信需要 Bridge？
统一接口协议，扩展新外设时无需改变CPU接口，符合低内聚高耦合特点  

4、请阅读官方提供的定时器源代码，阐述两种中断模式的异同，并分别针对每一种模式绘制状态移图。
定时器工作模式由ctrl[2:1]决定，状态机共有4个状态`IDLE`,`LOAD`,`CNT`,`INT`  
模式0为单次计数模式：计数减到0后产生中断，然后自动停止工作  
模式1为周期计数模式：计数减到0后自动回到IDLE状态

5、倘若中断信号流入的时候，在检测宏观 PC 的一级如果是一条空泡（你的 CPU 该级所有信息均为空）指令，此时会发生什么问题？在此例基础上请思考：在 P7 中，清空流水线产生的空泡指令应该保留原指令的哪些信息？
EPC错误，无效PC写入EPC无法eret跳回；BD位丢失，失去延迟槽指令信息

6、为什么 jalr 指令为什么不能写成 jalr $31, $31？
jalr意思为跳转回$31旧值，同时将PC+8写入$31,如果目标寄存器和源寄存器相同，一旦指令执行完W阶段，源寄存器的值就会丢失，如果重新执行该指令会进入死循环，比如
```MIPS
jalr $31,$31
add $1,$2,$3
```
假如add发生溢出异常，则EPC写入jalr的PC地址，但是在检测到add溢出异常之前，jalr已经将新值写入$31中，因此丢失了原来的跳转地址，导致程序流错乱
