module bound_flasher (
  input  wire        clk,
  input  wire        rst_n,
  input  wire        flick,
  output reg  [15:0] lamp
);

//==================================================
localparam IDLE = 3'd0,
           UP1  = 3'd1,
           DN1  = 3'd2,
           UP2  = 3'd3,
           DN2  = 3'd4,
           UP3  = 3'd5,
           DN3  = 3'd6;

localparam POS_5  = 4'd5;
localparam POS_10 = 4'd10;
localparam POS_15 = 4'd15;

//==================================================
reg [2:0] state, next_state;
reg [3:0] pos, next_pos;

//==================================================
// 1. FF 
//==================================================

  always @(posedge clk or negedge rst_n) begin
  if (rst_n == 1'b0) begin
    state <= IDLE;
    pos   <= 4'd0;
  end else begin
    state <= next_state;
    pos   <= next_pos;
  end
end

//==================================================
// 2. COMB logic find next_pos next_state
//==================================================
always @(state or pos or flick) begin
  next_state = state;
  next_pos   = pos;

  case (state)

    IDLE: begin
      next_pos = 0;
      if (flick) next_state = UP1;
    end

    UP1: begin
      if (pos == POS_5) begin
        next_state = DN1;
        next_pos   = POS_5 - 1;
      end else next_pos = pos + 1;
    end

    DN1: begin
      if (pos == 0) begin
        next_state = UP2;
        next_pos   = 1;
      end else next_pos = pos - 1;
    end

    UP2: begin
      if ((pos == POS_5 && flick) || (pos == POS_10 && flick)) begin
        next_state = DN1;
        next_pos   = pos - 1;
      end
      else if (pos == POS_10) begin
        next_state = DN2;
        next_pos   = POS_10 - 1;
      end
      else next_pos = pos + 1;
    end

    DN2: begin
      if (pos == POS_5) begin
        next_state = UP3;
        next_pos   = POS_5 + 1;
      end else next_pos = pos - 1;
    end

    UP3: begin
      if (pos == POS_10 && flick) begin
        next_state = DN2;
        next_pos   = POS_10 - 1;
      end
      else if (pos == POS_15) begin
        next_state = DN3;
        next_pos   = POS_15 - 1;
      end
      else next_pos = pos + 1;
    end

    DN3: begin
      if (pos == 0) next_state = IDLE;
      else next_pos = pos - 1;
    end

    default: begin
      next_state = IDLE;
      next_pos   = 0;
    end

  endcase
end

//==================================================
// 3. OUTPUT 
//==================================================
always @(pos) begin
  lamp = (16'hFF_FF >> (15 - pos));
end

endmodule