module mainfsm(
    input  logic       clk,
    input  logic       reset,
    input  logic [6:0] op,
    input  logic       zero,
    output logic [1:0] ALUSrcA,
    output logic [1:0] ALUSrcB,
    output logic [1:0] ResultSrc,
    output logic       AdrSrc,
    output logic [1:0] ALUOp,
    output logic       IRWrite,
    output logic       PCWrite,
    output logic       RegWrite,
    output logic       MemWrite
	);

	typedef enum logic [3:0] {
		 FETCH,
		 DECODE,
		 MEMADR,
		 MEMREAD,
		 MEMWB,
		 MEMWRITE,
		 EXECUTER,
		 ALUWB,
		 EXECUTEI,
		 JAL_EXEC,
		 JAL_WB,
		 BEQ
	} statetype;

	statetype state, nextstate;

	logic Branch;
	logic PCUpdate;

	always_ff @(posedge clk or posedge reset) begin
		 if (reset)
			  state <= FETCH;
		 else
			  state <= nextstate;
	end

	always_comb begin
		 case (state)

			  FETCH: nextstate = DECODE;

			  DECODE: begin
					case (op)
						 7'b0000011: nextstate = MEMADR;
						 7'b0100011: nextstate = MEMADR;
						 7'b0110011: nextstate = EXECUTER;
						 7'b0010011: nextstate = EXECUTEI;
						 7'b1101111: nextstate = JAL_EXEC;
						 7'b1100011: nextstate = BEQ;
						 default:    nextstate = FETCH;
					endcase
			  end

			  MEMADR: begin
					case (op)
						 7'b0000011: nextstate = MEMREAD;
						 7'b0100011: nextstate = MEMWRITE;
						 default:    nextstate = FETCH;
					endcase
			  end

			  MEMREAD:  nextstate = MEMWB;
			  MEMWB:    nextstate = FETCH;
			  MEMWRITE: nextstate = FETCH;
			  EXECUTER: nextstate = ALUWB;
			  ALUWB:    nextstate = FETCH;
			  EXECUTEI: nextstate = ALUWB;

			  JAL_EXEC: nextstate = JAL_WB;
			  JAL_WB:   nextstate = FETCH;

			  BEQ:      nextstate = FETCH;

			  default:  nextstate = FETCH;

		 endcase
	end

	always_comb begin

		 ALUSrcA   = 2'b00;
		 ALUSrcB   = 2'b00;
		 ResultSrc = 2'b00;
		 AdrSrc    = 1'b0;
		 ALUOp     = 2'b00;
		 IRWrite   = 1'b0;
		 RegWrite  = 1'b0;
		 MemWrite  = 1'b0;
		 Branch    = 1'b0;
		 PCUpdate  = 1'b0;

		 case (state)

			  FETCH: begin
					AdrSrc    = 0;
					IRWrite   = 1;
					ALUSrcA   = 2'b00;
					ALUSrcB   = 2'b10;
					ALUOp     = 2'b00;
					ResultSrc = 2'b10;
					PCUpdate  = 1;
			  end

			  DECODE: begin
					ALUSrcA = 2'b01;
					ALUSrcB = 2'b01;
					ALUOp   = 2'b00;
			  end

			  MEMADR: begin
					ALUSrcA = 2'b10;
					ALUSrcB = 2'b01;
					ALUOp   = 2'b00;
			  end

			  MEMREAD: begin
					ResultSrc = 2'b00;
					AdrSrc    = 1'b1;
			  end

			  MEMWB: begin
					ResultSrc = 2'b01;
					RegWrite  = 1'b1;
			  end

			  MEMWRITE: begin
					AdrSrc   = 1'b1;
					MemWrite = 1'b1;
			  end

			  EXECUTER: begin
					ALUSrcA = 2'b10;
					ALUSrcB = 2'b00;
					ALUOp   = 2'b10;
			  end

			  ALUWB: begin
					ResultSrc = 2'b00;
					RegWrite  = 1'b1;
			  end

			  EXECUTEI: begin
					ALUSrcA = 2'b10;
					ALUSrcB = 2'b01;
					ALUOp   = 2'b10;
			  end

			  JAL_EXEC: begin
					ALUSrcA  = 2'b01;
					ALUSrcB  = 2'b10;
					ALUOp    = 2'b00;
					PCUpdate = 1'b1;
			  end

			  JAL_WB: begin
					ResultSrc = 2'b00;
					RegWrite  = 1'b1;
			  end

			  BEQ: begin
					ALUSrcA = 2'b10;
					ALUSrcB = 2'b00;
					ALUOp   = 2'b01;
					Branch  = 1'b1;
			  end

		 endcase
	end

	always_comb begin
		 PCWrite = PCUpdate | (Branch & zero);
	end

endmodule