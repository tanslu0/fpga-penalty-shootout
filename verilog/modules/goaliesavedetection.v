module goalieSaveDetection(CLOCK_50, resetn, puck_active, puck_x, puck_y, goalie_x, goalie_y, goalie_save);
  input CLOCK_50, resetn, puck_active;
  input [9:0] puck_x, goalie_x;
  input [8:0] puck_y, goalie_y;

  output reg goalie_save;

  // Coordinates represent the centres of the sprites.
  // Adjust these dimensions to match your sprites.
  parameter [10:0] PUCK_RADIUS = 11'd8, GOALIE_HALF_WIDTH = 11'd12, GOALIE_HALF_HEIGHT = 11'd8;

  wire [10:0] horizontal_reach, vertical_reach;
  wire overlap_x, overlap_y;

  assign horizontal_reach = PUCK_RADIUS + GOALIE_HALF_WIDTH;
  assign vertical_reach = PUCK_RADIUS + GOALIE_HALF_HEIGHT;

  // Check horizontal overlap without unsigned subtraction.
  assign overlap_x = ({1'b0, puck_x} + horizontal_reach >= {1'b0, goalie_x}) &&
      ({1'b0, goalie_x} + horizontal_reach >= {1'b0, puck_x});

  // Check vertical overlap without unsigned subtraction.
  assign overlap_y = ({2'b0, puck_y} + vertical_reach >= {2'b0, goalie_y}) && 
      ({2'b0, goalie_y} + vertical_reach >= {2'b0, puck_y});

  always @(posedge CLOCK_50) begin
    if (!resetn) begin
      goalie_save <= 0;
    end 
    else if (puck_active && overlap_x && overlap_y) begin
      // Keep the save registered until the round resets.
      goalie_save <= 1;
    end
  end
endmodule
