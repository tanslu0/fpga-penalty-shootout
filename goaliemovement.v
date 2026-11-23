module goalieMovement(CLOCK_50, player_x, puck_x, shoot, goalieSpeed, goalie_x, goalie_y, resetn);
  input CLOCK_50, resetn, shoot;
  input [9:0] player_x, puck_x;
  input [2:0] goalieSpeed;

  output reg [9:0] goalie_x;
  output [8:0] goalie_y;

  // Example VGA coordinates. Adjust for your rink and goalie width.
  parameter [9:0] X_MIN = 10'd260, X_MAX = 10'd380, X_START = 10'd320;
  parameter [8:0] Y_FIXED = 9'd100;

  // Number of movement updates to wait after shooting.
  parameter [7:0] REACTION_TICKS = 8'd6;

  reg [19:0] slow_count;
  reg puck_active;
  reg [7:0] reaction_count;
  reg [2:0] shot_speed;

  wire enable60;
  wire [9:0] tracking_x;
  wire [9:0] target_x;
  wire [9:0] step_x;

  assign enable60 = (slow_count == 20'd833332);
  assign goalie_y = Y_FIXED;

  // Track the player before shooting and the puck afterward.
  assign tracking_x = puck_active ? puck_x : player_x;

  assign target_x = (tracking_x < X_MIN) ? X_MIN : (tracking_x > X_MAX) ? X_MAX : tracking_x;

  // Hold the selected speed for the entire shot.
  assign step_x = {7'b0, (puck_active ? shot_speed : goalieSpeed)};

  always @(posedge CLOCK_50) begin
    if (!resetn) begin
      slow_count <= 0;
      goalie_x <= X_START;
      puck_active <= 0;
      reaction_count <= 0;
      shot_speed <= 0;
    end 
    else begin
      if (enable60) begin
        slow_count <= 0;
      end 
      else begin
        slow_count <= slow_count + 1;
      end

      if (shoot && !puck_active) begin
        puck_active <= 1;
        shot_speed <= goalieSpeed;
        reaction_count <= REACTION_TICKS;
      end 
      else if (enable60) begin
        if (reaction_count != 0) begin
          // Stay still during the reaction delay.
          reaction_count <= reaction_count - 1'b1;
        end 
        else begin
          if (goalie_x > target_x) begin
            // Move left without overshooting the target.
            if ((goalie_x - target_x) <= step_x) begin
              goalie_x <= target_x;
            end 
            else begin
              goalie_x <= goalie_x - step_x;
            end
          end 
          else if (goalie_x < target_x) begin
            // Move right without overshooting the target.
            if ((target_x - goalie_x) <= step_x) begin
              goalie_x <= target_x;
            end 
            else begin
              goalie_x <= goalie_x + step_x;
            end
          end
        end
      end
    end
  end
endmodule


/*module goalieMovement(CLOCK_50, player_x, puck_x, shoot, goalieSpeed, goalie_x, goalie_y, resetn);
  input CLOCK_50, resetn, shoot;
  input [9:0] player_x, puck_x;
  input [2:0] goalieSpeed;

  output reg [9:0] goalie_x;
  output [8:0] goalie_y;

  // Example VGA coordinates. Adjust for your rink and goalie width.
  parameter [9:0] X_MIN = 10'd292, X_MAX = 10'd348, X_START = 10'd320;
  parameter [8:0] Y_FIXED = 9'd100;

  // Number of movement updates to wait after shooting.
  parameter [7:0] REACTION_TICKS = 8'd6;

  reg [19:0] slow_count;
  reg puck_active;
  reg [7:0] reaction_count;
  reg [2:0] shot_speed;

  wire enable60;
  wire [9:0] tracking_x;
  wire [9:0] target_x;
  wire [9:0] step_x;

  assign enable60 = (slow_count == 20'd833332);
  assign goalie_y = Y_FIXED;

  // Track the player before shooting and the puck afterward.
  assign tracking_x = puck_active ? puck_x : player_x;

  assign target_x = (tracking_x < X_MIN) ? X_MIN : (tracking_x > X_MAX) ? X_MAX : tracking_x;

  // Hold the selected speed for the entire shot.
  assign step_x = {7'b0, goalieSpeed};

  always @(posedge CLOCK_50) begin
    if (!resetn) begin
      slow_count <= 0;
      goalie_x <= X_START;
      puck_active <= 0;
      reaction_count <= 0;
      shot_speed <= 0;
    end 
    else begin
      if (enable60) begin
        slow_count <= 0;
      end 
      else begin
        slow_count <= slow_count + 1;
      end

      if (shoot && !puck_active) begin
        puck_active <= 1;
        shot_speed <= goalieSpeed;
        reaction_count <= REACTION_TICKS;
      end 
      else if (enable60) begin
        if (reaction_count != 0) begin
          // Stay still during the reaction delay.
          reaction_count <= reaction_count - 1'b1;
        end 
        else begin
          if (goalie_x > target_x) begin
            // Move left without overshooting the target.
            if ((goalie_x - target_x) <= step_x) begin
              goalie_x <= target_x;
            end 
            else begin
              goalie_x <= goalie_x - step_x;
            end
          end 
          else if (goalie_x < target_x) begin
            // Move right without overshooting the target.
            if ((target_x - goalie_x) <= step_x) begin
              goalie_x <= target_x;
            end 
            else begin
              goalie_x <= goalie_x + step_x;
            end
          end
        end
      end
    end
  end
endmodule*/
