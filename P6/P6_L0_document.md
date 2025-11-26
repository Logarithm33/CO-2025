## P 6 用Verilog搭建流水线cpu
### 设计要求
设计一个五级流水线处理器，支持add, sub, and, or, slt, sltu, lui  
addi, andi, ori  
lb, lh, lw, sb, sh, sw  
mult, multu, div, divu, mfhi, mflo, mthi, mtlo  
beq, bne, jal, jr指令，指令集扩展了很多，主要增加了基本r型运算，基本i型运算，store/load指令，乘除指令，跳转指令  
根据要求，我应该设计以下几种模块
### 模块设计
IM和DM由官方tb实现，不用再自行设计

**splitter（分位器）**   
内部逻辑与P5完全相同  

**GRF（通用寄存器堆）**   
内部逻辑与P5完全相同，去除display语句   

**ALU（算数逻辑运算单元）**   
内部逻辑与P5完全相同，增加了slt和sltu两种运算

**EXT（扩展单元）**  
接口设置和内部计算逻辑与P5相同

**NPC（寻址单元）**  
接口设置和内部计算逻辑与P5相同  
将每一个不同的跳转地址的运算放到模块外进行运算，方便数据向下流水

**Controller(控制信号)**  
控制信号设计采用了指令驱动法，以控制信号为主体，当检测为某些指令时置1

对r型指令，根据func译码为指定指令信号，并与OPcode输出信号用与门连接  

为了降低复杂度，采取对指令分类的方式译码
|指令类型|包含指令|
|:-----:|:----:|
|r型计算指令|add,sub,and,or,slt,sltu|
|i型计算指令|addi,andi,ori,lui|
|md型计算指令|mult,multu,div,divu|
|md型其他指令|mfhi,mflo,mthi,mtlo|
|load型指令|lw,lh,lb|
|store型指令|sw,sh,sb|
|branch型跳转指令|beq,bne|

|控制信号|位数|说明|
|:-----:|:----:|:----:|
|RegDst|2|2'b00 : rt <br> 2'b01 : rd <br> 2'b10 : $31|
|RegWrite|1|GRF写入使能信号|
|ALUsrc|1|1'b0 : GRF[rt] <br> 1'b1 : imm32|
|MemToReg|1|1'b1 : DM读出的数据 <br> 1'b0 : ALUresult|
|Branch|1|branch类型跳转信号|
|Jump|1|jal,jr跳转指令|
|EXTop|1|1'b1 : 符号扩展 <br> 1'b0 : 零扩展|
|Jrsign|1|Jr信号|
|ResultSign|2|2'b00 : ALU结果 <br> 2'b01 : HI寄存器 <br> 2'b10 : LO寄存器 <br> 2'b11 : PC+8|
|StoreType|2|2'b00 : 不储存数据 <br> 2'b01 : sw <br> 2'b10 : sh <br> 2'b11 : sb|
|LoadType|2|2'b00 : 不读出数据 <br> 2'b01 : lw <br> 2'b10 : lh <br> 2'b11 : lb|
|BranchType|2|2'b00 : beq跳转条件 <br> 2'b01 : bne跳转条件|
|ALUop|4|在ALU和ctrl中根据opcode和func生成|
|MDop|2|2'b00 : mult <br> 2'b01 : multu <br> 2'b10 : div <br> 2'b11 : divu|
|MDStart|1|md模块start信号|
|MDSign|1|是否涉及md指令|
|HIWe|1|HI寄存器使能|
|LOWe|1|LO寄存器使能|

|ALUop|操作|对应指令|
|:----:|:--:|:--:|
|4'b0000|A + B|add,lw,sw|
|4'b0001|A - B|sub,beq|
|4'b0010| A &#124; B |ori|
|4'b0011|A & B|
|4'b0100|{ B[15:0], 16'h0000 }|lui|
|4'b0101|A < B则置1|
|4'b0110|A < B则置1（无符号）|

对于TuseRsD,TuseRtD，TnewD三个信号，基本逻辑不变，将新增指令分别找出对应的值即可  

**forward (转发控制器)**   
内部逻辑与P5完全相同

**stall (阻塞控制器)**   
内部逻辑与P5完全相同  
为了实现md的模拟周期，当E级正在使用md模块且D级为md指令时，将D级指令阻塞  

**md (乘除模块)**   
专门用于计算乘除指令的模块  
|接口|位数|方向|说明|
|:----:|:--:|:--:|:--:|
|clk|1|I|时钟信号|
|reset|1|I|复位信号|
|start|1|I|md模块开始计算信号|
|A|32|I|运算数A|
|B|32|I|运算数B|
|MDop|2|I|运算符|
|HIWe|1|I|HI寄存器使能|
|LOWe|1|I|LO寄存器使能|
|HI|32|O|HI寄存器|
|LO|32|O|LO寄存器|
|busy|1|O|md模块是否运作|

为了实现p6要求的模拟周期，我在模块内部设置了一个寄存器counter计时器  
为了运算结果不在倒计时周期内被修改，在md模块内置三个寄存器A_r,B_r,MDop_r负责在start置1周期内保存运算数和运算符  
为了便于计算，将计算结果和写入HILO寄存器同时放在最后一个周期  

**be (store译码模块)**   
由于添加了sh和sb指令，将store类型指令的译码放到dm前执行，根据ctrl译码出来的StoreType对ByteEn和writeData进行译码  
| StoreTypeM | 指令类型 | 说明                                  |
|:----:|:--:|:--:|
| 2'b01    | sw | 写一个字（4 字节）                          |
| 2'b10    | sh | 写半字（2 字节，对齐到半字边界）                   |
| 2'b11    | sb | 写字节（1 字节）                           |
| 其他         | 无写入  | ByteEn = 4'b0000，writeDataM = 0 |

| StoreTypeM | addressM | ByteEn | writeDataM                         |
|:----:|:--:|:--:|:--:|
| 2'b01     | 00~11    | 1111   | originDataM                        |
| 2'b10     | 0x       | 0011   | {16'b0, originDataM[15:0]}         |
| 2'b10     | 1x       | 1100   | {originDataM[15:0], 16'b0}         |
| 2'b11     | 00       | 0001   | {24'b0, originDataM[7:0]}          |
| 2'b11     | 01       | 0010   | {16'b0, originDataM[7:0], 8'b0}    |
| 2'b11     | 10       | 0100   | {8'b0, originDataM[7:0], 16'b0}    |
| 2'b11     | 11       | 1000   | {originDataM[7:0], 24'b0}          |
| default   | 任意     | 0000   | 32'h00000000                       |

**de (load译码模块)**   
由于添加了lh和lb指令，将load类型指令的译码放到dm后执行，根据ctrl译码出来的LoadType对readData进行加工  
| LoadTypeM | addressM | readDataM                                      |
|:----:|:--:|:--:|
| 3'b001    | 00       | {24'b0, rawReadDataM[7:0]}                    |
| 3'b001    | 01       | {24'b0, rawReadDataM[15:8]}                   |
| 3'b001    | 10       | {24'b0, rawReadDataM[23:16]}                  |
| 3'b001    | 11       | {24'b0, rawReadDataM[31:24]}                  |
| 3'b010    | 00       | {{24{rawReadDataM[7]}},  rawReadDataM[7:0]}   |
| 3'b010    | 01       | {{24{rawReadDataM[15]}}, rawReadDataM[15:8]}  |
| 3'b010    | 10       | {{24{rawReadDataM[23]}}, rawReadDataM[23:16]} |
| 3'b010    | 11       | {{24{rawReadDataM[31]}}, rawReadDataM[31:24]} |
| 3'b011    | 0           | {16'b0, rawReadDataM[15:0]}                      |
| 3'b011    | 1           | {16'b0, rawReadDataM[31:16]}                     |
| 3'b100    | 0           | {{16{rawReadDataM[15]}}, rawReadDataM[15:0]}     |
| 3'b100    | 1           | {{16{rawReadDataM[31]}}, rawReadDataM[31:16]}    |
| 3'b000    | x           | rawReadDataM                                     |
| default   | x           | rawReadDataM                                     |

### 思考题
1.为什么需要有单独的乘除法部件而不是整合进 ALU？为何需要有独立的 HI、LO 寄存器？   
ALU 中的加、减、与、或、比较本质上是组合逻完成的运算，而乘法、除法属于多周期运算，整合在一起会降低cpu效率，且乘除法结果是64位，alu结果是32位  

2.真实的流水线 CPU 是如何使用实现乘除法的？请查阅相关资料进行简单说明。   
方式一：多周期独立乘除单元,与课下实际搭建的乘除模块最为接近  
方式二：乘法流水线化（高性能 CPU）在高端 CPU 中：乘法器本身被拆成多级流水线，每拍都可以接收一条新的 mul，每拍都能输出一个结果  

3.请结合自己的实现分析，你是如何处理 Busy 信号带来的周期阻塞的？  
将busy传入到mips顶层电路中并传入stall模块，如果检测到busy置1且D级指令需要用到md模块，就阻塞至md模块运算完毕  

4.请问采用字节使能信号的方式处理写指令有什么好处？（提示：从清晰性、统一性等角度考虑）   
统一了所有Store指令的处理逻辑，避免了占用额外访存周期     

5.请思考，我们在按字节读和按字节写时，实际从 DM 获得的数据和向 DM 写入的数据是否是一字节？在什么情况下我们按字节读和按字节写的效率会高于按字读和按字写呢？    
DM在实际上读写的仍是32位数据，只是在de模块中根据信号进行截取和扩展，当进行字符串处理等情况下字节效率更高      

6.为了对抗复杂性你采取了哪些抽象和规范手段？这些手段在译码和处理数据冲突的时候有什么样的特点与帮助？    
控制与数据通路严格分离，使用AT法判断是否阻塞，将访存抽象为be+de两级，防止指令混乱    

7.在本实验中你遇到了哪些不同指令类型组合产生的冲突？你又是如何解决的？相应的测试样例是什么样的？    
五种指令冲突：lw-use指令冲突，强制stall一拍；  
alu-use指令冲突，M级转发至E级；  
乘法-mf指令冲突，busy信号阻塞至乘法运算完毕；  
HILO连续写冲突，解决方案同上；  
运算+branch冲突，将比较器前提至D级并利用转发通路。  

8.如果你是手动构造的样例，请说明构造策略，说明你的测试程序如何保证覆盖了所有需要测试的情况。
首先按指令功能划分为算术运算、访存、分支跳转、乘除法、HI/LO 访问等多个测试模块，每个模块分别对对应指令进行功能正确性验证；其次在每一类指令中同时构造普通数据与边界数据（如 0、最大正数、负数、符号扩展边界等），以验证符号扩展、溢出、对齐等细节行为；再次，针对流水线特有问题，专门构造了 ALU→ALU 转发、Load→Use 阻塞、乘除法 Busy 阻塞、HI/LO 相关指令依赖、分支与写回交叉等典型数据与控制冒险组合，用于验证转发与暂停机制是否正确生效。  

