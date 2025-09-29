//-----------------------------------------------------------------------------
//
// Title        : MultiCycle RISC Processor
// Authors      : Jihad AWad, Laith Ahmad, Amr Zedan
//
//-----------------------------------------------------------------------------
//
//-----------------------------------------------------------------------------
//
// Description : A simple RISC Processor that can do basic ALU operations, and
// supports multiple load/store types as well as branch, jump and return and call
// instructions.
//
//-----------------------------------------------------------------------------

//`timescale 1ps / 1ps
module tb_computer();
  reg clk, reset;
    
  
  // Control unit signals
  wire IRWrite, PCWriteUncond, PCWrite, MemWrite, RegWrite;
  wire [1:0] PCSrc, ALUSrcA, ALUSrcB, MemToReg, RegDst, RegSrc2, MemRead, ALUop;
  wire ExtOp, ExtOp2, MemInData, RegSrc1;			  
  wire z,v,n;
  
  // ALU
  wire [15:0] ALUresult;
  wire [1:0] ALUCtrl;
  wire [15:0] ALU_operand1, ALU_operand2;
  
  // Instruction Info
  wire [15:0] instruction;
  wire [3:0] opcode;
  wire mode;
  wire [3:0] state;
  
  // Partial Memories and Register File
  // Not the actual size for memories, check the module for info
  wire [7:0] instruction_mem [0:99];
  wire [7:0] data_mem [0:99];
  wire [15:0] regArray [0:7];
  
  // Memory address and data in/out
  wire [15:0] data_out_instruction_memory, address_instruction_memory;	
  wire [15:0] data_in_data_memory, data_out_data_memory;
  wire [16:0] address_data_memory;
  
  // ASCII representation of the instruction
  wire [255:0] instruction_ascii;

  always #10 clk = ~clk;

  initial begin
    clk = 1;		
	reset = 0;
    #10000 $finish;
  end
  
  decode_instruction_to_ascii decode(
  .instruction(instruction),
  .ascii(instruction_ascii)
  );

  computer dut (
    .clk(clk),
    .address_instruction_memory(address_instruction_memory),
    .data_out_instruction_memory(data_out_instruction_memory),
    .data_in_data_memory(data_in_data_memory),
    .data_out_data_memory(data_out_data_memory),
    .address_data_memory(address_data_memory),
    .MemRead(MemRead),
    .MemWrite(MemWrite),
    .reset(reset),
    .state(state),
    .ALUresult(ALUresult),
    .ALUOp(ALUop),
    .opcode(opcode),
    .mode(mode),
    .IRWrite(IRWrite),
    .RegSrc1(RegSrc1),
    .PCWriteUncond(PCWriteUncond),
    .PCWrite(PCWrite),
    .PCSrc(PCSrc),
    .ALUSrcA(ALUSrcA),
    .ALUSrcB(ALUSrcB),
    .MemToReg(MemToReg),
    .RegDst(RegDst),
    .RegSrc2(RegSrc2),
    .ALUCtrl(ALUCtrl),
    .ExtOp(ExtOp),
    .RegWrite(RegWrite),
    .MemInData(MemInData),
    .ExtOp2(ExtOp2),
	.regArray(regArray),
	.z(z),
	.v(v),
	.n(n),
	.instruction(instruction),
	.instruction_mem(instruction_mem),
	.data_mem(data_mem),
	.ALU_operand1(ALU_operand1),
	.ALU_operand2(ALU_operand2)
  );

endmodule			

// Checks opcode and mode to tell what instruction we're on	in ascii, for clarity
module decode_instruction_to_ascii(
	input [15:0] instruction,	  
	output reg [255:0] ascii
);

reg [3:0] opcode;
reg [2:0] Rd, Rs1, Rs2, I_Rd, I_Rs, S_Rs;
reg mode;

wire [7:0] ascii_Rd, ascii_Rs1, ascii_Rs2, ascii_I_Rd, ascii_I_Rs;

// Convert register numbers to ascii
bin_to_ascii_3bit convert_Rd (.bin(Rd), .ascii(ascii_Rd));
bin_to_ascii_3bit convert_Rs1 (.bin(Rs1), .ascii(ascii_Rs1));
bin_to_ascii_3bit convert_Rs2 (.bin(Rs2), .ascii(ascii_Rs2));
bin_to_ascii_3bit convert_I_Rd (.bin(I_Rd), .ascii(ascii_I_Rd));
bin_to_ascii_3bit convert_I_Rs (.bin(I_Rs), .ascii(ascii_I_Rs));

  	always @(instruction) begin
	    opcode <= instruction[15:12];
	    mode <= instruction[11];
	    Rd <= instruction[11:9];
	    Rs1 <= instruction[8:6];
	    Rs2 <= instruction[5:3];
	    I_Rd <= instruction[10:8];
	    I_Rs <= instruction[7:5];
	end
	
	always @(*) begin
	    case (opcode)
	        4'h0: ascii <= {"AND R", ascii_Rd, ", R", ascii_Rs1, ", R", ascii_Rs2};
	        4'h1: ascii <= {"ADD R", ascii_Rd, ", R", ascii_Rs1, ", R", ascii_Rs2};
	        4'h2: ascii <= {"SUB R", ascii_Rd, ", R", ascii_Rs1, ", R", ascii_Rs2};
	        4'h3: ascii <= {"ADDI R", ascii_I_Rd, ", R", ascii_I_Rs, ", imm"};
	        4'h4: ascii <= {"ANDI R", ascii_I_Rd, ", R", ascii_I_Rs, ", imm"};
	        4'h5: ascii <= {"LW R", ascii_I_Rd, ", R", ascii_I_Rs, ", imm"};
	        4'h6: ascii <= mode ? {"LBs R", ascii_I_Rd, ", R", ascii_I_Rs, ", imm"} : {"LBu R", ascii_I_Rd, ", R", ascii_I_Rs, ", imm"};
	        4'h7: ascii <= {"SW R", ascii_I_Rd, ", R", ascii_I_Rs, ", imm"};
	        4'h8: ascii <= mode ? {"BGTZ R", ascii_I_Rd, ", imm"} : {"BGT R", ascii_I_Rd,", R", ascii_I_Rs, ", imm"};
	        4'h9: ascii <= mode ? {"BLTZ R", ascii_I_Rd, ", imm"} : {"BLT R", ascii_I_Rd,", R", ascii_I_Rs, ", imm"};
	        4'hA: ascii <= mode ? {"BEQZ R", ascii_I_Rd, ", imm"} : {"BEQ R", ascii_I_Rd,", R", ascii_I_Rs, ", imm"};
	        4'hB: ascii <= mode ? {"BNEZ R", ascii_I_Rd, ", imm"} : {"BNE R", ascii_I_Rd,", R", ascii_I_Rs, ", imm"};
	        4'hC: ascii <= {"JMP"};
	        4'hD: ascii <= {"CALL"};
	        4'hE: ascii <= "RET";
	        4'hF: ascii <= {"Sv R", ascii_Rd, ", imm"};
	        default: ascii <= "UNKNOWN";
	    endcase
	end

endmodule

// Converts the register number in binary to ascii
module bin_to_ascii_3bit(
	input [2:0] bin,
	output reg [7:0] ascii
);
	always @(*) begin
		case (bin)
		  3'b000: ascii = "0";
		  3'b001: ascii = "1";
		  3'b010: ascii = "2";
		  3'b011: ascii = "3";
		  3'b100: ascii = "4";
		  3'b101: ascii = "5";
		  3'b110: ascii = "6";
		  3'b111: ascii = "7";
		  default: ascii = "X";
		endcase
	end
endmodule 


//----------------------------------------------------------------------------------
// A module that connects the CPU module with the instruction and data memories
module computer (
  input clk, reset,
  output [15:0] address_instruction_memory, 
  output [15:0] data_out_instruction_memory,
  output [15:0] data_in_data_memory, data_out_data_memory,
  output [16:0] address_data_memory,
  output MemWrite,
  output [3:0] state,
  output [15:0] ALUresult,
  output [1:0] ALUOp, MemRead,
  output [3:0] opcode,
  output mode,
  output IRWrite, RegSrc1, PCWriteUncond, PCWrite,
  output [1:0] PCSrc, ALUSrcA, ALUSrcB, MemToReg, RegDst, RegSrc2, ALUCtrl,
  output ExtOp, RegWrite, MemInData, ExtOp2,
  output [15:0] regArray [0:7],
  output z,v,n,
  output [15:0] instruction,
  output [7:0] instruction_mem [0: 99],
  output [7:0] data_mem [0: 99],
  output [15:0] ALU_operand1, ALU_operand2,
);

  instructionMemory inst_memory(	   
    .address(address_instruction_memory),
    .data_out(data_out_instruction_memory),
	.mem_view(instruction_mem)
  );

  dataMemory data_memory(	
    .clk(clk),
    .address(address_data_memory),
    .dataIn(data_in_data_memory),
    .memRead(MemRead), 
    .memWrite(MemWrite),
    .dataOut(data_out_data_memory),
	.mem_view(data_mem)
  );

  CPU cpu(
    .data_out_data_memory(data_out_data_memory),
    .data_out_instruction_memory(data_out_instruction_memory), 
    .clk(clk),
    .reset(reset),
    .data_in_data_memory(data_in_data_memory),
    .address_data_memory(address_data_memory),
    .address_instruction_memory(address_instruction_memory),
    .MemWrite(MemWrite),
    .MemRead(MemRead),
    .state(state),
    .ALU_result(ALUresult),
    .ALUOp(ALUOp),
    .opcode(opcode),
    .mode(mode),
    .IRWrite(IRWrite),
    .RegSrc1(RegSrc1),
    .PCWriteUncond(PCWriteUncond),
    .PCWrite(PCWrite),
    .PCSrc(PCSrc),
    .ALUSrcA(ALUSrcA),
    .ALUSrcB(ALUSrcB),
    .MemToReg(MemToReg),
    .RegDst(RegDst),
    .RegSrc2(RegSrc2),
    .ALUCtrl(ALUCtrl),
    .ExtOp(ExtOp),
    .RegWrite(RegWrite),
    .MemInData(MemInData),
    .ExtOp2(ExtOp2),
	.regArray(regArray),
	.z(z),
	.v(v),
	.n(n),
	.instruction(instruction),
	.ALU_operand1(ALU_operand1),
	.ALU_operand2(ALU_operand2)
  );

endmodule

//----------------------------------------------------------------------------------
// A module that connects the control unit and the datapath together
module CPU (
  input [15:0] data_out_data_memory, data_out_instruction_memory, 
  input clk, reset,
  output [15:0] data_in_data_memory, address_instruction_memory,	
  output [16:0] address_data_memory,
  output MemWrite,
  output [3:0] state,
  output [15:0] ALU_result,
  output [1:0] ALUOp, MemRead,
  output [3:0] opcode,
  output mode,
  output IRWrite, RegSrc1, PCWriteUncond, PCWrite,
  output [1:0] PCSrc, ALUSrcA, ALUSrcB, MemToReg, RegDst, RegSrc2, ALUCtrl,
  output ExtOp, RegWrite, MemInData, ExtOp2,
  output [15:0] regArray [0:7],
  output z,n,v,
  output [15:0] instruction,
  output [15:0] ALU_operand1, ALU_operand2,
);
  wire [3:0] stateCU;
  assign state = stateCU;

  control_unit cu (
    .clk(clk),
    .reset(reset),
    .mode(mode),
    .opcode(opcode),
    .IRWrite(IRWrite),
    .RegSrc1(RegSrc1),
    .RegSrc2(RegSrc2),
    .PCWriteUncond(PCWriteUncond),
    .PCSource(PCSrc),
    .ALUSrcA(ALUSrcA),
    .ALUSrcB(ALUSrcB),
    .ALUOp(ALUOp),
    .ExtOp(ExtOp),
    .ExtOp2(ExtOp2),
    .RegDst(RegDst),
    .RegWrite(RegWrite),
    .MemInData(MemInData),
    .MemRead(MemRead),
    .MemWrite(MemWrite),
    .MemToReg(MemToReg),		  
    .state(stateCU)
  );

  datapath dp (
    .MemInData(MemInData),
    .MemToReg(MemToReg),
    .RegSrc1(RegSrc1),
    .RegSrc2(RegSrc2),
    .RegDst(RegDst),
    .RegWrite(RegWrite),
    .IRWrite(IRWrite),
    .ExtOp(ExtOp),
    .ExtOp2(ExtOp2),
    .clk(clk),
    .reset(reset),
    .data_out_instruction_memory(data_out_instruction_memory),
    .data_out_data_memory(data_out_data_memory),
    .ALUSrcA(ALUSrcA),
    .ALUSrcB(ALUSrcB),
    .PCWrite(PCWrite),
    .PCSrc(PCSrc),
    .ALUCtrl(ALUCtrl),
    .mode(mode),
    .opcode(opcode),
    .address_data_memory(address_data_memory),
    .address_instruction_memory(address_instruction_memory),
    .data_in_data_memory(data_in_data_memory),
    .z(z),
    .n(n),
    .v(v),
    .ALU_result(ALU_result),
	.regArray(regArray),
	.instruction(instruction),
	.ALU_operand1(ALU_operand1),
	.ALU_operand2(ALU_operand2)
  );

  PCcontrol pc_control(
    .opcode(opcode), 
    .z(z), .v(v), .n(n),
    .pcWriteUncond(PCWriteUncond),
    .state(stateCU),
    .pcWrite(PCWrite)
  );

  ALUcontrol ALU_control(
    .ALUop(ALUOp),
    .ALUctrl(ALUCtrl)
  );

endmodule

module datapath ( 
  input MemInData, RegSrc1,
   		RegWrite, IRWrite, PCWrite,
    	ExtOp, ExtOp2, clk, reset,  	
  input [15:0] data_out_instruction_memory, data_out_data_memory,
  input [1:0] ALUSrcA, ALUSrcB, PCSrc, ALUCtrl, RegSrc2, RegDst, MemToReg,		
  
  output [3:0] opcode, 
  output mode,
  output [15:0] address_instruction_memory, data_in_data_memory,   
  output [16:0] address_data_memory,
  output z, n, v, //flags
  output [15:0] ALU_result,
  output [15:0] regArray [0:7],	
  output [15:0] instruction,
  output [15:0] ALU_operand1, ALU_operand2,
);

  wire [2:0] Rs1, Rs2, Rd; 
  wire [15:0] PC;

  assign PC = address_instruction_memory;
  
  wire [15:0] BUS1, BUS2, B_operand, A_operand, 
        extended_immediate_I, extended_immediate_S,
        jumpTargetAddress, Next_PC, ALUOut, result;

  wire [15:0] MDROut;
  wire [2:0] Rs1_regFile; //selected rs1 input from the mux
  wire [2:0] Rs2_regFile; //selected rs2 input from the mux
  wire [2:0] Rd_regFile; //selected rd input from the mux
  wire [2:0] I_Rd;
  wire [2:0] I_Rs;
  wire [2:0] S_Rd;
  wire [4:0] I_immediate;
  wire [8:0] S_immediate;
  wire [2:0] S_Rs;
  wire [15:0] extended_load; //for lbu and lbs
  
  assign opcode = instruction[15:12];
  assign mode = instruction[11];
  assign Rd = instruction[11:9]; //Rd in R type and RS in S-type
  assign I_Rd = instruction[10:8]; //Rd in I type
  
  // R-type
  assign Rs1 = instruction[8:6];
  assign Rs2 = instruction[5:3];
  //I-type
  assign I_Rs = instruction[7:5];
  //S-type
  assign S_Rs = instruction[11:9];
  
  assign I_immediate = instruction[4:0];
  assign S_immediate = instruction[8:0];
  														 
  assign jumpTargetAddress = {PC[15:13], {instruction[11:0],1'b0}}; 

  assign address_data_memory = ALUOut;
  
  
  flop IR (.out(instruction), .clk(clk), .writeEn(IRWrite), .in(data_out_instruction_memory), .reset(reset));
  flop A (.out(A_operand), .clk(clk), .writeEn(1'b1), .in(BUS1), .reset(reset));
  flop B (.out(B_operand), .clk(clk), .writeEn(1'b1), .in(BUS2), .reset(reset)); 
  flop pc(.out(address_instruction_memory), .clk(clk), .writeEn(PCWrite), .in(Next_PC), .reset(reset));
  flop ALUout(.out(ALUOut), .clk(clk), .writeEn(1'b1),.in(ALU_result), .reset(reset));
  flop MDR(.out(MDROut), .clk(clk), .writeEn(1'b1), .in(data_out_data_memory), .reset(reset));

  reg_file file (
    .clk(clk),
    .regWrite(RegWrite),
    .regDst(Rd_regFile), .regSrc1(Rs1_regFile),
    .regSrc2(Rs2_regFile),
    .bus_w(result),
    .out1(BUS1), .out2(BUS2),
	.regArray(regArray)
  );

  ALU alu(
    .ALUCtrl(ALUCtrl), 
    .a(ALU_operand1), 
    .b(ALU_operand2),
    .zero(z), 
    .overflow(v), 
    .negative(n),
    .result(ALU_result) 
  );
  
  // Register Source Muxes
  mux2x1 #(3) RegSrc1_mux (.a(I_Rs), .b(Rs1), .select(RegSrc1), .out(Rs1_regFile));
  mux4x1 #(3) RegSrc2_mux (.a(S_Rs), .b(I_Rd), .c(Rs2) , .d(3'b111) , .select(RegSrc2), .out(Rs2_regFile));
  mux4x1 #(3) RegDst_mux (.a(I_Rd), .b(S_Rs), .c(3'b111) , .d(3'bxxx) , .select(RegDst), .out(Rd_regFile));
  
  // ALU Source Muxes
  mux4x1 #(16) ALUSrcA_mux (.a(A_operand), .b(PC), .c(16'b0), .d(16'bx), .select(ALUSrcA), .out(ALU_operand1));
  mux4x1 ALUSrcB_mux (.a(extended_immediate_I), .b(B_operand), .c(extended_immediate_I <<< 1), .d(16'bx), .select(ALUSrcB), .out(ALU_operand2));
  
  // Chooses the next PC
  mux4x1 pc_mux(.a(PC + 2'b10), .b(ALUOut), .c(jumpTargetAddress), .d(B_operand), .select(PCSrc), .out(Next_PC));
  
  // Chooses the input to the memory
  mux2x1 MemInData_mux(.a(extended_immediate_S), .b(B_operand), .select(MemInData), .out(data_in_data_memory));
  
  // Chooses the input to the destination register
  mux4x1 BUS_W_mux(.a(ALUOut), .b(extended_load), .c(PC), .d(MDROut), .select(MemToReg), .out(result));
  
  extender #(5) ext_I(.in(I_immediate), .sign_ext(ExtOp), .out(extended_immediate_I));
  extender #(9) ext_S(.in(S_immediate), .sign_ext(1'b1), .out(extended_immediate_S));
  extender #(8) ext_MDR(.in(MDROut[7:0]), .sign_ext(ExtOp2), .out(extended_load));

endmodule


module control_unit(
    input [3:0] opcode,
	input clk, reset, mode,
	
	output reg IRWrite, RegSrc1, PCWriteUncond, 
    output reg [1:0] PCSource, ALUSrcA, ALUSrcB, ALUOp, RegSrc2, RegDst, MemToReg, MemRead,
    output reg ExtOp, RegWrite, MemInData, MemWrite, ExtOp2,
    output reg [3:0] state
);

    // Define the states (state numbers could be changed)
    parameter InstructionFetch = 4'b0000, 
              InstructionDecode = 4'b0001, 
              AddressComputation = 4'b0010, 
              LoadAccess = 4'b0011, 
              StoreAccess = 4'b0100,
              ALUComputationR = 4'b0101,
              ResultStoreALU = 4'b0110,
              BranchCompletion = 4'b0111,
              ALUComputationI = 4'b1001, 
              ResultStoreMem = 4'b1100,
              Call = 4'b1101,
              Return = 4'b1110;

    // Define the opcodes
    parameter AND = 4'b0000, ADD = 4'b0001, SUB = 4'b0010, 
              ANDI = 4'b0100, ADDI = 4'b0011, LW = 4'b0101, 
              SW = 4'b0111, BGT = 4'b1000, LB=4'b0110, 
              BLT = 4'b1001, BEQ = 4'b1010, BNE = 4'b1011, 
              JMP = 4'b1100, CALL = 4'b1101, RET = 4'b1110,
			  SV = 4'b1111;
			  

	always @(negedge reset)	begin
		state <= InstructionFetch;
		// Reset important control signals
        IRWrite <= 0;  
        PCWriteUncond <= 0; 
        RegWrite <= 0; 
        MemRead <= 2'b00;
		MemWrite <= 0; 
        
		end
			
												 
	
	//Controls the stages taken by each instruction
	always @(posedge clk) begin
		
		case (state)  
			
			InstructionFetch :
				state <= InstructionDecode;
			
			InstructionDecode : 
				begin
				
					case (opcode)
							
						AND, ADD, SUB: 
							state <= ALUComputationR;   //R-type computation			  
						
						LW, SW, LB, SV : 
							state <= AddressComputation; //memory address calculation
										
						BEQ, BNE, BGT, BLT : 
							state <= BranchCompletion; //Branch completion
										
						JMP, CALL : 
							state <= InstructionFetch; //jmp,call instructions finished	
						
						ANDI, ADDI: 
							state <= ALUComputationI;  // I-type computation
								
						RET : 
							state <= Return;	//RET completion
						
					
					endcase
			 
				end
			
			// When the ALU Result is calculated, store it
			ALUComputationI, ALUComputationR : 
				state <= ResultStoreALU;					
		  	
			
			// After memory address is calculated, write in or read the memory
			AddressComputation :  
				case (opcode)
					LW, LB : state <= LoadAccess;
					SW, SV : state <= StoreAccess;
				endcase
		
			// Store the memory output 		
			LoadAccess :
				state <= ResultStoreMem;
			
			
			StoreAccess, ResultStoreMem, ResultStoreALU, BranchCompletion, Return : 
				state <= InstructionFetch;
			
		endcase	
	
	end

    //Sets the control signals in each stage
	always @(*) begin
            // Reset important control signals
            IRWrite <= 0;  
            PCWriteUncond <= 0; 
            RegWrite <= 0; 
            MemRead <= 2'b00;
			MemWrite <= 0; 
            
			  
            case (state)
                InstructionFetch: begin
                    IRWrite <= 1;
                    PCWriteUncond <= 1;
                    PCSource <= 2'b00;
                end

                InstructionDecode: begin
                    //Preparing the branch address
					ALUSrcA <= 2'b01; //PC
                    ExtOp <= 1; //Sign extend Immediate new place!!!!!!!!!
					ALUSrcB <= 2'b10; //Extended Shifted Immediate
                    ALUOp <= 2'b00; //ADD
					
					
					if (opcode == JMP || opcode == CALL) begin
						PCSource <= 2'b10; //jmp target address
						PCWriteUncond <= 1; //Write to the PC unconditionally
						if (opcode == CALL)	begin
							RegDst <= 2'b10; //R7
							MemToReg <= 2'b10; //PC + 2
							RegWrite <= 1;
						end
						
					end	
					
					//R-type instructions
					else if (opcode == AND || opcode == ADD || opcode == SUB) begin
						RegDst <= 2'b01;
						RegSrc1 <= 1;
						RegSrc2 <= 2'b10;
					end
					
					else if (opcode == LW || opcode == LB || opcode == ADDI || opcode == ANDI  ) begin
						RegSrc1 <= 0;
						RegDst <= 2'b00;
						end
												  
					else if (opcode == SW || opcode == BEQ || opcode == BNE || opcode == BGT || opcode == BLT) begin
						RegSrc1 <= 0;
						RegSrc2 <= 2'b01;
					end
					
					else if (opcode == SV)
						RegSrc2 <= 2'b00; 
						
					else if (opcode == RET)
						RegSrc2 <= 2'b11;
						
					/*else begin
						RegSrc1 <= 0;
						if (opcode == SV)
							RegSrc2 <= 2'b00;
						else if(opcode == RET)
							RegSrc2 <= 2'b11;
						else //Branches
							ExtOp <= 1;
							RegSrc2 <= 2'b01;
						end*/
					
                end
				
				Return: begin
                    PCWriteUncond <= 1;
                    PCSource <= 2'b11;
                end
				
				BranchCompletion: begin
					ALUOp <= 2'b11; // Reverse Sub
                    PCWriteUncond <= 0;
                    PCSource <= 2'b01;
					ALUSrcB <= 2'b01;
					if (mode == 0)
						ALUSrcA <= 2'b00; // Compare with RS
					else
						ALUSrcA <= 2'b10; // Compare with R0
						
                end

                AddressComputation: begin
					if (opcode == SV) begin
                    	ALUSrcA <= 2'b10;
                    	ALUSrcB <= 2'b01; 
						ExtOp <= 1; // sign extend immediate
					end	   
					
					else begin
						ALUSrcA <= 2'b00;
                    	ALUSrcB <= 2'b00; 
					end
                    
					ALUOp <= 2'b00; // ADD
                    
                end

				LoadAccess: begin
                    MemWrite <= 0;
					if(opcode == LW)
						MemRead <= 2'b01;
					else
						MemRead <= 2'b10;
                end

                StoreAccess: begin
					MemRead <= 2'b00; 
					if (opcode == SV)
						MemInData <= 0;
					else // SW
						MemInData <= 1;
					
                    MemWrite <= 1;
                end

                ALUComputationR: begin
                    ALUSrcA <= 2'b00;
                    ALUSrcB <= 2'b01;
					if (opcode == ADD)
					    ALUOp <= 2'b00;
					else if (opcode == AND)
						ALUOp <= 2'b10;
					else   //SUB
						ALUOp <= 2'b01;
                   
                end
				
				ALUComputationI: begin
                    ALUSrcA <= 2'b00;
                    ALUSrcB <= 2'b00;
					if (opcode == ADDI) begin
						ALUOp <= 2'b00;
						ExtOp <= 1; //signed extended Immediate
						end
					
					else begin //ANDI
						ALUOp <= 2'b10;
						ExtOp <= 0; //zero extended Immediate
						end
                end
				
                ResultStoreALU: begin  
                    RegWrite <= 1;
					MemToReg <= 2'b00;
                end

                ResultStoreMem: begin
                    RegWrite <= 1;
					if (opcode != LW) begin	
						MemToReg <= 2'b01;
						if (mode == 0)	//LBu
							ExtOp2 <= 0;
						else   //LBs
                			ExtOp2 <= 1; 
					end
					
					else
						MemToReg <= 2'b11;
				end
              
            endcase
        end
    
endmodule


// Translates ALUOp into a control signal for the ALU
module ALUcontrol (
	input [1:0] ALUop,
	output reg [1:0] ALUctrl
); 

parameter ADD = 2'b00,
		  SUB = 2'b01,
		  AND = 2'b10,
		  RSUB = 2'b11;
			  

	always @* begin 
		case (ALUop)
			AND : ALUctrl = AND;
			SUB: ALUctrl = SUB;
			ADD: ALUctrl = ADD;
			RSUB: ALUctrl = RSUB;
		endcase
	end
	
endmodule

// Can perform ADD, SUB, AND, and Reverse SUB
module ALU (
	input [1:0] ALUCtrl, 
	input signed [15:0] a, [15:0] b,
	output zero, negative,
	output reg overflow,
	output reg signed [15:0] result 
);						

parameter ADD = 2'b00,
		  SUB = 2'b01,
		  AND = 2'b10,
		  RSUB = 2'b11;	// Reverse Sub
		  
	reg [1:0] carry;

	assign zero = (result == 0);
	assign negative = result[15];
	
	
	always @(*) begin
		
		case (ALUCtrl)
			
			ADD : begin
				result = a + b;
				// If the sign of both operands is the same but the result is different
				// it's overflow
				overflow = ((a[15] & b[15] & ~result[15]) | (~a[15] & ~b[15] & result[15]));
				end
			
			SUB : begin
				result = a - b;
				// if a - -b and the result is negative, or -a - b and the result is postive
        		overflow = ((a[15] & ~b[15] & ~result[15]) | (~a[15] & b[15] & result[15]));
				end
				
			AND  : result = a & b;
			
			RSUB : begin
				result = b - a;
				// Same as sub but the operands are reversed
				overflow = ((b[15] & ~a[15] & ~result[15]) | (~b[15] & a[15] & result[15]));
				end
			
		endcase
		
	end	
	
endmodule


// Controls when a value is written to the PC
module PCcontrol (
	input [3:0] opcode, 
	input z, n, v,	//flags
	input pcWriteUncond, // A control siganl from main control to indicate that the write should occur without checking the flags (jmp and call case)
	input [3:0] state,
	output pcWrite
);


	parameter BNE = 4'b1011,
			  BEQ = 4'b1010,
			  BLT = 4'b1001,
			  BGT = 4'b1000;	 
			  
	wire branch;
	
	assign branch = (	( (opcode == BNE) && !z ) || 
						( (opcode == BEQ) &&  z ) || 
					    ( (opcode == BGT) && !z && !(n ^ v) ) || 
					    ( (opcode == BLT) &&  (n ^ v) ) 
					); 

					
	assign pcWrite = ( (state == 7) && branch ) || pcWriteUncond;

endmodule 

// 8 16-bit Registers where R0 is always 0
module reg_file(
    input clk,
    input regWrite,
    input [2:0] regDst, regSrc1, regSrc2,
    input [15:0] bus_w,
    output reg [15:0] out1, out2,
    output reg [15:0] regArray [0:7],
);

initial begin
    regArray = '{0, 0, 0, 0, 0, 0, 0, 0};
end

	always @(*) begin //Reading the register file can be done asynchronously										  
			out1 = regArray[regSrc1];
			out2 = regArray[regSrc2];	
	end
	
	always @(posedge clk)
		if (regWrite)
			if(regDst != 3'b0)	 //Ignore writes to R0
				regArray[regDst] <= bus_w;
	
endmodule

module instructionMemory
(
    input [15:0] address,
    output [15:0] data_out,
	// So we can look at the memory without crashing from the size
    output wire [7:0] mem_view [0:99], 
);	  
	// 2^16 addresses -> 0xFFFF
    reg [7:0] mem [0: 16'hFFFF];

    // Initial instructions in memory (We put various instructions here in the testing part!)
    initial begin	
       $readmemh("input.dat", mem,  0, 150);
    end

    assign data_out = {mem[address + 1], mem[address]}; // Read two bytes (Little Endian)

    // Assign the first 100 address of mem to the view memory
    genvar i;
    generate
        for (i = 0; i < 100; i = i + 1) begin : mem_view_gen
            assign mem_view[i] = mem[i];
        end
    endgenerate

endmodule


module dataMemory 	
(
	input clk, memWrite,
	input [16:0] address, // length of address is explained below
	input [15:0] dataIn,
	input [1:0] memRead,
	output reg [15:0] dataOut,
	// So we can look at the memory without crashing from the size
	output wire [7:0] mem_view [0:99],
);

/*
	Maximum address that can be reached:
	base register + 5 bit immediate signed value
	2^16 - 1      + 15
	= 65550 = 0x1000E 
	which needs 17 bits as address
*/
// Byte addressable memory
reg [7:0] mem [0:20'h1000E];

	//Memory write is sensetive to the clock
	always @(posedge clk)
		// Only the store instruction will write to memory and it writes a word (2 bytes)
		if (memWrite) begin
			// Little endian
			mem[address] <= dataIn[7:0];
			mem[address + 1] <= dataIn[15:8];
			end
	
	//Memory read is not sensetive to the clock	
	always @*
		if (memRead != 2'b00)
			if (memRead == 2'b10)
				dataOut = {8'b0, mem[address]};	//Load only a byte (appended with zeros)
			else if (memRead == 2'b01)
				dataOut = {mem[address + 1], mem[address]};	// Load two bytes
			  
	// Assign the first 100 address of mem to the view memory
	genvar i;
    generate
        for (i = 0; i < 100; i = i + 1) begin : mem_view_gen
            assign mem_view[i] = mem[i];
        end
    endgenerate
	
endmodule

// Register with enable
module flop (  
	output reg [15:0] out,
	input clk,
	input writeEn,
	input [15:0] in,
	input reset
);						

	always @(negedge reset) 
			out <= 0;		
			 
		
	always @(posedge clk) begin
		if (writeEn)
			out <= in; 
	end
	
endmodule


// Custom width 2x1 Mux	
module mux2x1 #(parameter WIDTH = 16) 	 
(
	input [WIDTH-1:0] a, b,     
    input select,  
    output [WIDTH-1:0] out    
);

	assign out = select ? b : a;

endmodule 


// Custom width 4x1 Mux
module mux4x1  #(parameter WIDTH = 16) 	
(   
	input [WIDTH-1:0] a, b, c, d,  	 
	input [1:0] select,	 
	output reg [WIDTH-1:0] out
);
	
	
	always @* begin 
	
		case (select) 
			2'b00 : out = a;
			2'b01 : out = b;
			2'b10 : out = c;
			2'b11 : out = d;
		endcase
end


endmodule 

// Variable extender that supports multiple
// input sizes
module extender (in, sign_ext, out);
	parameter in_size = 5; //default size of input = 5 bits
	input sign_ext;
	input [in_size-1:0] in;
	output reg [15:0] out;
	integer i;
	reg sign;
	always@(sign_ext,in) begin
		out = in;
		//sign_ext = 0 -> zero extend
		if (sign_ext == 0) begin 
			for (i = in_size; i < 16; i = i + 1)
				out[i] = 0;	
		end					 
		
		else begin	// sign extend
			sign = in[in_size - 1]; // get the sign of the input
			for (i = in_size; i < 16; i = i + 1)
				out[i] = sign;
		end
	end			  
	
endmodule