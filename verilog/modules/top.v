// ECE241 hockey: physical DE1-SoC VGA, 160x120/9-bit background framebuffer.
// Gameplay stays in 640x480 units; rendering converts coordinates by >> 2.

/*module top (
    input CLOCK_50,
    input [3:0] KEY,
    input [9:0] SW,
    inout PS2_CLK,
    inout PS2_DAT,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
    output [7:0] VGA_R, VGA_G, VGA_B,
    output VGA_HS, VGA_VS, VGA_CLK, VGA_BLANK_N, VGA_SYNC_N
);
    // KEY[0] reset, SW[9] round restart; either resets the game state.
    wire resetn = KEY[0] & ~SW[9];
    wire w_key,a_key,s_key,d_key,j_key,k_key,l_key;
    keyboardinput keyboard (
        .CLOCK_50(CLOCK_50), .reset(~resetn),
        .PS2_CLK(PS2_CLK), .PS2_DAT(PS2_DAT),
        .w_down(w_key), .a_down(a_key), .s_down(s_key), .d_down(d_key),
        .j_down(j_key), .k_down(k_key), .l_down(l_key)
    );
    // Switch backup for player movement; KEY buttons for aiming and shooting.
    wire w = w_key | SW[0];
    wire a = a_key | SW[1];
    wire s = s_key | SW[2];
    wire d = d_key | SW[3];
    wire j = j_key | ~KEY[2];
    wire k = k_key | ~KEY[1];
    wire l = l_key | ~KEY[3];
    wire [9:0] player_x,puck_x,goalie_x;
    wire [8:0] player_y,puck_y,goalie_y,aim;
    wire [2:0] shot_power,goalie_speed;
    wire [15:0] vx,vy;
    wire x_negative,y_negative,shoot,puck_active;
    wire goal,miss,goalie_save;
    wire [9:0] shot_leds;
    wire [6:0] power_hex;

    playermovement player (
        .w(w),.a(a),.s(s),.d(d),.CLOCK_50(CLOCK_50),
        .player_x(player_x),.player_y(player_y),.resetn(resetn)
    );
    shooting shot (
        .CLOCK_50(CLOCK_50), .KEY(resetn), .LEDR(shot_leds),
        .HEX0(power_hex), .j(j), .k(k), .l(l),
        .shoot(shoot), .shot_power(shot_power), .aim(aim)
    );
    trajectory angle_to_velocity (
        .angle(aim),.power(shot_power),.vx(vx),.vy(vy),
        .x_negative(x_negative),.y_negative(y_negative)
    );
    puckpossession puck (
        .player_x(player_x),.player_y(player_y),.CLOCK_50(CLOCK_50),
        .shoot(shoot),.vx(vx),.vy(vy),.xnegative(x_negative),
        .ynegative(y_negative),.puck_x(puck_x),.puck_y(puck_y),
        .resetn(resetn),.puck_active(puck_active),
        .stop_puck(goal | miss | goalie_save)
    );
    goalieSpeed random_goalie_speed (
        .CLOCK_50(CLOCK_50),.resetn(resetn),.goalieSpeed(goalie_speed)
    );
    goalieMovement goalie (
        .CLOCK_50(CLOCK_50),.player_x(player_x),.puck_x(puck_x),
        .shoot(shoot),.goalieSpeed(goalie_speed),
        .goalie_x(goalie_x),.goalie_y(goalie_y),.resetn(resetn)
    );
    goalieSaveDetection save_check (
        .CLOCK_50(CLOCK_50),.resetn(resetn),.puck_active(puck_active),
        .puck_x(puck_x),.puck_y(puck_y),.goalie_x(goalie_x),
        .goalie_y(goalie_y),.goalie_save(goalie_save)
    );
    goal_detection goal_check (
        .puck_x(puck_x),.puck_y({1'b0,puck_y}),
        .puck_active(puck_active),.goal(goal),.miss(miss), .CLOCK_50(CLOCK_50), .resetn(resetn)
    );
    // Latch a round result until reset. Save takes priority over goal/miss.
    reg scored, missed;
    always @(posedge CLOCK_50) begin
        if (!resetn) begin scored <= 1'b0; missed <= 1'b0; end
        else if (goalie_save) begin scored <= 1'b0; missed <= 1'b0; end
        else if (goal) scored <= 1'b1;
        else if (miss) missed <= 1'b1;
    end
    assign LEDR = {scored, goalie_save, missed, shot_leds[6:0]};
    assign HEX0 = power_hex;
    assign HEX1 = scored ? 7'b0010000 : 7'b1111111; // S-like indicator
    assign HEX2 = goalie_save ? 7'b0010010 : 7'b1111111;
    assign HEX3 = missed ? 7'b0101011 : 7'b1111111;
    assign HEX4 = 7'b1111111;
    assign HEX5 = 7'b1111111;

    wire [7:0] draw_x;
    wire [6:0] draw_y;
    wire [8:0] draw_color;
    wire draw_write;
    hockey_renderer graphics (
        .clock(CLOCK_50),.resetn(resetn),
        .player_x(player_x),.player_y(player_y),
        .puck_x(puck_x),.puck_y(puck_y),
        .goalie_x(goalie_x),.goalie_y(goalie_y),.aim(aim),
        .x(draw_x),.y(draw_y),.color(draw_color),.write(draw_write)
    );
    vga_adapter #(
        .RESOLUTION("160x120"),.COLOR_DEPTH(9),
        .BACKGROUND_IMAGE("//VSRV2/D.Homes$/zhukev22/Downloads/re/rink.mif")
    ) VGA (
        .resetn(resetn),.clock(CLOCK_50),
        .color(draw_color),.x(draw_x),.y(draw_y),.write(draw_write),
        .VGA_R(VGA_R),.VGA_G(VGA_G),.VGA_B(VGA_B),
        .VGA_HS(VGA_HS),.VGA_VS(VGA_VS),
        .VGA_CLK(VGA_CLK),.VGA_BLANK_N(VGA_BLANK_N),
        .VGA_SYNC_N(VGA_SYNC_N)
    );
endmodule

// Full-frame background redraw plus overlays. This avoids trails and preserves
// rink features beneath moving objects. ~1.2ms per redraw at 50 MHz.
module hockey_renderer (
    input clock,resetn,
    input [9:0] player_x,puck_x,goalie_x,
    input [8:0] player_y,puck_y,goalie_y,aim,
    output [7:0] x,output [6:0] y,
    output reg [8:0] color,output write
);
    localparam S_READ = 2'd0, S_DRAW = 2'd1, S_NEXT = 2'd2;
    reg [1:0] state;
    reg [7:0] px;
    reg [6:0] py;
    reg [7:0] player_lx,puck_lx,goalie_lx;
    reg [6:0] player_ly,puck_ly,goalie_ly;
    reg [8:0] aim_snap;
    assign x = px;
    assign y = py;
    assign write = (state == S_DRAW) && resetn;
    wire [14:0] address = ({8'b0,py} << 7) + ({8'b0,py} << 5) + {7'b0,px};
    wire [8:0] original_pixel;
    background_rom background (.address(address),.clock(clock),.q(original_pixel));

    // Work with signed differences so objects render correctly near borders.
    wire signed [9:0] pdx = $signed({2'b00,px}) - $signed({2'b00,player_lx});
    wire signed [9:0] pdy = $signed({3'b000,py}) - $signed({3'b000,player_ly});
    wire signed [9:0] kdx = $signed({2'b00,px}) - $signed({2'b00,puck_lx});
    wire signed [9:0] kdy = $signed({3'b000,py}) - $signed({3'b000,puck_ly});
    wire signed [9:0] gdx = $signed({2'b00,px}) - $signed({2'b00,goalie_lx});
    wire signed [9:0] gdy = $signed({3'b000,py}) - $signed({3'b000,goalie_ly});
    wire [9:0] apx = (pdx < 0) ? -pdx : pdx;
    wire [9:0] apy = (pdy < 0) ? -pdy : pdy;
    wire [9:0] akx = (kdx < 0) ? -kdx : kdx;
    wire [9:0] aky = (kdy < 0) ? -kdy : kdy;
    wire [9:0] agx = (gdx < 0) ? -gdx : gdx;
    wire [9:0] agy = (gdy < 0) ? -gdy : gdy;

    // The sprite radii are in logical 160x120 pixels.
    wire puck_circle = (aky == 0 && akx <= 2) ||
        (aky == 1 && akx <= 1) || (aky == 2 && akx <= 0);
    wire player_circle = (apy == 0 && apx <= 5) ||
        (apy == 1 && apx <= 4) || (apy == 2 && apx <= 4) ||
        (apy == 3 && apx <= 4) || (apy == 4 && apx <= 3) ||
        (apy == 5 && apx == 0);
    wire goalie_box = (agx <= 3) && (agy <= 2);

    // Aim: 0 right, 90 up, 180 left, 270 down.
    // 8-way arrow with shaft at radius 7..13 and a visible arrowhead.
    reg [2:0] direction;
    always @(*) begin
        if (aim_snap < 23 || aim_snap >= 338) direction = 0;
        else if (aim_snap < 68) direction = 1;
        else if (aim_snap < 113) direction = 2;
        else if (aim_snap < 158) direction = 3;
        else if (aim_snap < 203) direction = 4;
        else if (aim_snap < 248) direction = 5;
        else if (aim_snap < 293) direction = 6;
        else direction = 7;
    end
    reg arrow_pixel;
    always @(*) begin
        arrow_pixel = 1'b0;
        case (direction)
            3'd0: arrow_pixel = (pdx >= 7 && pdx <= 13 && apy == 0) ||
                                  (pdx == 13 && apy <= 2);
            3'd1: arrow_pixel = ((pdx >= 7 && pdx <= 13) && pdy == -pdx) ||
                                  (pdx == 13 && pdy <= -11 && pdy >= -13);
            3'd2: arrow_pixel = (pdy <= -7 && pdy >= -13 && apx == 0) ||
                                  (pdy == -13 && apx <= 2);
            3'd3: arrow_pixel = ((pdx <= -7 && pdx >= -13) && pdy == pdx) ||
                                  (pdx == -13 && pdy <= -11 && pdy >= -13);
            3'd4: arrow_pixel = (pdx <= -7 && pdx >= -13 && apy == 0) ||
                                  (pdx == -13 && apy <= 2);
            3'd5: arrow_pixel = ((pdx <= -7 && pdx >= -13) && pdy == -pdx) ||
                                  (pdx == -13 && pdy >= 11 && pdy <= 13);
            3'd6: arrow_pixel = (pdy >= 7 && pdy <= 13 && apx == 0) ||
                                  (pdy == 13 && apx <= 2);
            3'd7: arrow_pixel = ((pdx >= 7 && pdx <= 13) && pdy == pdx) ||
                                  (pdx == 13 && pdy >= 11 && pdy <= 13);
        endcase
    end
    always @(*) begin
        color = original_pixel;
        if (arrow_pixel) color = 9'b111_110_000; // yellow aim indicator
        if (player_circle) begin
            if (apy >= 4) color = 9'b000_000_111; // dark blue helmet edge
            else if (apx == 4 || apy == 3) color = 9'b111_111_111; // jersey trim
            else color = 9'b111_000_000; // red player
        end
        if (puck_circle) begin
            color = 9'b000_000_000; // black puck
        end
        if (goalie_box) begin
            if (agy == 2 || agx == 3) color = 9'b111_111_111;
            else color = 9'b000_000_111;
        end
    end
    always @(posedge clock) begin
        if (!resetn) begin
            state <= S_READ;
            px <= 0; py <= 0;
            player_lx <= 80;player_ly <= 100;
            puck_lx <= 80;puck_ly <= 92;
            goalie_lx <= 80;goalie_ly <= 25;
            aim_snap <= 90;
        end else begin
            case (state)
                S_READ: state <= S_DRAW;
                S_DRAW: state <= S_NEXT;
                S_NEXT: begin
                    if (px == 159) begin
                        px <= 0;
                        if (py == 119) begin
                            py <= 0;
                            player_lx <= player_x[9:2]; player_ly <= player_y[8:2];
                            puck_lx <= puck_x[9:2]; puck_ly <= puck_y[8:2];
                            goalie_lx <= goalie_x[9:2]; goalie_ly <= goalie_y[8:2];
                            aim_snap <= aim;
                        end else py <= py + 1'b1;
                    end else px <= px + 1'b1;
                    state <= S_READ;
                end
                default: state <= S_READ;
            endcase
        end
    end
endmodule
*/

module top (
    input CLOCK_50,
    input [3:0] KEY,
    input [9:0] SW,
    inout PS2_CLK,
    inout PS2_DAT,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
    output [7:0] VGA_R, VGA_G, VGA_B,
    output VGA_HS, VGA_VS, VGA_CLK, VGA_BLANK_N, VGA_SYNC_N
);


	// Keyboard inputs
    wire w_key, a_key, s_key, d_key, j_key, k_key, l_key, r_key;
    // KEY[0] resets the match.
	 wire match_resetn = KEY[0] & ~r_key;
    // The scoreboard resets each round automatically.
    wire round_reset;
    wire resetn = match_resetn & ~round_reset;

    wire [2:0] goals, attempts;
    wire [1:0] round_message;
    wire round_done, game_over, won;

    wire play_enabled = !round_done && !game_over && !round_reset;

   

    keyboardinput keyboard (
        .CLOCK_50(CLOCK_50),
        .reset(~KEY[0] | round_reset),
        .PS2_CLK(PS2_CLK),
        .PS2_DAT(PS2_DAT),
        .w_down(w_key),
        .a_down(a_key),
        .s_down(s_key),
        .d_down(d_key),
        .j_down(j_key),
        .k_down(k_key),
        .l_down(l_key),
		  .r_down(r_key)
    );

    // Keyboard and backup FPGA controls
    // SW[9] is not used for round reset.
    wire w = play_enabled && (w_key | SW[0]);
    wire a = play_enabled && (a_key | SW[1]);
    wire s = play_enabled && (s_key | SW[2]);
    wire d = play_enabled && (d_key | SW[3]);
    wire j = play_enabled && (j_key | ~KEY[2]);
    wire k = play_enabled && (k_key | ~KEY[1]);
    wire l = play_enabled && (l_key | ~KEY[3]);

    // Game signals
    wire [9:0] player_x, puck_x, goalie_x;
    wire [8:0] player_y, puck_y, goalie_y, aim;

    wire [2:0] shot_power, goalie_speed;
    wire [15:0] vx, vy;

    wire x_negative, y_negative;
    wire shoot, puck_active;
    wire goal, miss, goalie_save;

    wire [9:0] shot_leds;
    wire [6:0] power_hex;

    // Player movement
    playermovement player (
        .w(w), .a(a), .s(s), .d(d),
        .CLOCK_50(CLOCK_50),
        .player_x(player_x),
        .player_y(player_y),
        .resetn(resetn)
    );

    // Shooting
    shooting shot (
        .CLOCK_50(CLOCK_50),
        .KEY(resetn),
        .LEDR(shot_leds),
        .HEX0(power_hex),
        .j(j), .k(k), .l(l),
        .shoot(shoot),
        .shot_power(shot_power),
        .aim(aim)
    );

    // Calculate velocity from angle and power
    trajectory angle_to_velocity (
        .angle(aim),
        .power(shot_power),
        .vx(vx),
        .vy(vy),
        .x_negative(x_negative),
        .y_negative(y_negative)
    );

    // Puck movement
    puckpossession puck (
        .player_x(player_x),
        .player_y(player_y),
        .CLOCK_50(CLOCK_50),
        .shoot(shoot),
        .vx(vx),
        .vy(vy),
        .xnegative(x_negative),
        .ynegative(y_negative),
        .puck_x(puck_x),
        .puck_y(puck_y),
        .resetn(resetn),
        .puck_active(puck_active),
        .stop_puck(goal | miss | goalie_save |
                   round_done | game_over)
    );

    // Goalie speed
    goalieSpeed random_goalie_speed (
        .CLOCK_50(CLOCK_50),
        .resetn(resetn),
        .goalieSpeed(goalie_speed)
    );

    // Goalie movement
    goalieMovement goalie (
        .CLOCK_50(CLOCK_50),
        .player_x(player_x),
        .puck_x(puck_x),
        .shoot(shoot),
        .goalieSpeed(goalie_speed),
        .goalie_x(goalie_x),
        .goalie_y(goalie_y),
        .resetn(resetn)
    );

    // Goalie save detection
    goalieSaveDetection save_check (
        .CLOCK_50(CLOCK_50),
        .resetn(resetn),
        .puck_active(puck_active),
        .puck_x(puck_x),
        .puck_y(puck_y),
        .goalie_x(goalie_x),
        .goalie_y(goalie_y),
        .goalie_save(goalie_save)
    );

    // Goal detection
    goal_detection goal_check (
        .puck_x(puck_x),
        .puck_y({1'b0, puck_y}),
        .puck_active(puck_active),
        .goal(goal),
        .miss(miss),
        .CLOCK_50(CLOCK_50),
        .resetn(resetn)
    );

    // Reaching a rink boundary counts as a missed shot
    wire boundary_hit = puck_active &&
        ((puck_x <= 10'd196) ||
         (puck_x >= 10'd444) ||
         (puck_y <= 9'd36) ||
         (puck_y >= 9'd444));

    // Three-second timeout for unresolved shots
    reg [27:0] shot_timer;

    always @(posedge CLOCK_50) begin
        if (!resetn || !puck_active || round_done || game_over)
            shot_timer <= 0;
        else if (shot_timer < 150000000)
            shot_timer <= shot_timer + 1'b1;
    end

    wire shot_timeout = (shot_timer == 150000000);

    // Scoreboard
    scoreboard score (
        .clock(CLOCK_50),
        .match_resetn(match_resetn),
        .round_reset(round_reset),
        .goal(goal),
        .miss(miss),
        .save(goalie_save),
        .boundary_hit(boundary_hit),
        .shot_timeout(shot_timeout),
        .goals(goals),
        .attempts(attempts),
        .round_message(round_message),
        .round_done(round_done),
        .game_over(game_over),
        .won(won)
    );

    // Existing result indicators
    reg scored, missed;

    always @(posedge CLOCK_50) begin
        if (!resetn) begin
            scored <= 0;
            missed <= 0;
        end
        else if (goalie_save) begin
            scored <= 0;
            missed <= 0;
        end
        else if (goal)
            scored <= 1;
        else if (miss)
            missed <= 1;
    end

    assign LEDR = {scored, goalie_save, missed, shot_leds[6:0]};

    assign HEX0 = power_hex;
    assign HEX1 = scored ? 7'b0010000 : 7'b1111111;
    assign HEX2 = goalie_save ? 7'b0010010 : 7'b1111111;
    assign HEX3 = missed ? 7'b0101011 : 7'b1111111;

    // Match score only appears on VGA
    assign HEX4 = 7'b1111111;
    assign HEX5 = 7'b1111111;

    // VGA renderer signals
    wire [7:0] draw_x;
    wire [6:0] draw_y;
    wire [8:0] draw_color;
    wire draw_write;

    hockey_renderer graphics (
        .clock(CLOCK_50),
        .resetn(resetn),
        .freeze((round_done && round_message !=2'd0 ) || game_over),
        .goals(goals),
        .attempts(attempts),
        .round_message(round_message),
        .game_over(game_over),
        .won(won),
        .player_x(player_x),
        .player_y(player_y),
        .puck_x(puck_x),
        .puck_y(puck_y),
        .goalie_x(goalie_x),
        .goalie_y(goalie_y),
        .aim(aim),
        .x(draw_x),
        .y(draw_y),
        .color(draw_color),
        .write(draw_write)
    );

    // Provided VGA adapter
    vga_adapter #(
        .RESOLUTION("160x120"),
        .COLOR_DEPTH(9),
        .BACKGROUND_IMAGE("rink.mif")
    ) VGA (
        .resetn(match_resetn),
        .clock(CLOCK_50),
        .color(draw_color),
        .x(draw_x),
        .y(draw_y),
        .write(draw_write),
        .VGA_R(VGA_R),
        .VGA_G(VGA_G),
        .VGA_B(VGA_B),
        .VGA_HS(VGA_HS),
        .VGA_VS(VGA_VS),
        .VGA_CLK(VGA_CLK),
        .VGA_BLANK_N(VGA_BLANK_N),
        .VGA_SYNC_N(VGA_SYNC_N)
    );

endmodule


module hockey_renderer (
    input clock, resetn, freeze,
    input [2:0] goals, attempts,
    input [1:0] round_message,
    input game_over, won,
    input [9:0] player_x, puck_x, goalie_x,
    input [8:0] player_y, puck_y, goalie_y, aim,
    output [7:0] x,
    output [6:0] y,
    output reg [8:0] color,
    output write
);

    localparam S_READ = 2'd0;
    localparam S_DRAW = 2'd1;
    localparam S_NEXT = 2'd2;

    reg [1:0] state;

    reg [7:0] px;
    reg [6:0] py;

    reg [7:0] player_lx, puck_lx, goalie_lx;
    reg [6:0] player_ly, puck_ly, goalie_ly;

    reg [8:0] aim_snap;

    assign x = px;
    assign y = py;

    assign write = (state == S_DRAW) && resetn;

    // Original background image address
    wire [14:0] address =
        ({8'b0, py} << 7) +
        ({8'b0, py} << 5) +
        {7'b0, px};

    wire [8:0] original_pixel;

    background_rom background (
        .address(address),
        .clock(clock),
        .q(original_pixel)
    );

    // Signed distances to the player
    wire signed [9:0] pdx =
        $signed({2'b00, px}) -
        $signed({2'b00, player_lx});

    wire signed [9:0] pdy =
        $signed({3'b000, py}) -
        $signed({3'b000, player_ly});

    // Signed distances to the puck
    wire signed [9:0] kdx =
        $signed({2'b00, px}) -
        $signed({2'b00, puck_lx});

    wire signed [9:0] kdy =
        $signed({3'b000, py}) -
        $signed({3'b000, puck_ly});

    // Signed distances to the goalie
    wire signed [9:0] gdx =
        $signed({2'b00, px}) -
        $signed({2'b00, goalie_lx});

    wire signed [9:0] gdy =
        $signed({3'b000, py}) -
        $signed({3'b000, goalie_ly});

    // Absolute distances
    wire [9:0] apx = (pdx < 0) ? -pdx : pdx;
    wire [9:0] apy = (pdy < 0) ? -pdy : pdy;

    wire [9:0] akx = (kdx < 0) ? -kdx : kdx;
    wire [9:0] aky = (kdy < 0) ? -kdy : kdy;

    wire [9:0] agx = (gdx < 0) ? -gdx : gdx;
    wire [9:0] agy = (gdy < 0) ? -gdy : gdy;

    // Puck sprite
    wire puck_circle =
        (aky == 0 && akx <= 2) ||
        (aky == 1 && akx <= 1) ||
        (aky == 2 && akx <= 0);

    // Player sprite
    wire player_circle =
        (apy == 0 && apx <= 5) ||
        (apy == 1 && apx <= 4) ||
        (apy == 2 && apx <= 4) ||
        (apy == 3 && apx <= 4) ||
        (apy == 4 && apx <= 3) ||
        (apy == 5 && apx == 0);

    // Goalie sprite
    wire goalie_box =
        (agx <= 3) && (agy <= 2);

    // Eight graphical aiming directions
    reg [2:0] direction;

    always @(*) begin
        if (aim_snap < 23 || aim_snap >= 338)
            direction = 0;
        else if (aim_snap < 68)
            direction = 1;
        else if (aim_snap < 113)
            direction = 2;
        else if (aim_snap < 158)
            direction = 3;
        else if (aim_snap < 203)
            direction = 4;
        else if (aim_snap < 248)
            direction = 5;
        else if (aim_snap < 293)
            direction = 6;
        else
            direction = 7;
    end

    reg arrow_pixel;

    always @(*) begin
        arrow_pixel = 1'b0;

        case (direction)
            3'd0:
                arrow_pixel =
                    (pdx >= 7 && pdx <= 13 && apy == 0) ||
                    (pdx == 13 && apy <= 2);

            3'd1:
                arrow_pixel =
                    (pdx >= 7 && pdx <= 13 && pdy == -pdx) ||
                    (pdx == 13 && pdy <= -11 && pdy >= -13);

            3'd2:
                arrow_pixel =
                    (pdy <= -7 && pdy >= -13 && apx == 0) ||
                    (pdy == -13 && apx <= 2);

            3'd3:
                arrow_pixel =
                    (pdx <= -7 && pdx >= -13 && pdy == pdx) ||
                    (pdx == -13 && pdy <= -11 && pdy >= -13);

            3'd4:
                arrow_pixel =
                    (pdx <= -7 && pdx >= -13 && apy == 0) ||
                    (pdx == -13 && apy <= 2);

            3'd5:
                arrow_pixel =
                    (pdx <= -7 && pdx >= -13 && pdy == -pdx) ||
                    (pdx == -13 && pdy >= 11 && pdy <= 13);

            3'd6:
                arrow_pixel =
                    (pdy >= 7 && pdy <= 13 && apx == 0) ||
                    (pdy == 13 && apx <= 2);

            3'd7:
                arrow_pixel =
                    (pdx >= 7 && pdx <= 13 && pdy == pdx) ||
                    (pdx == 13 && pdy >= 11 && pdy <= 13);
        endcase
    end

    // Scoreboard graphics from MIF
    wire overlay_on;
    wire [8:0] overlay_color;

    scoreboard_mif scoreboard_graphics (
        .clock(clock),
        .px(px),
        .py(py),
        .goals(goals),
        .attempts(attempts),
        .round_message(round_message),
        .game_over(game_over),
        .won(won),
        .overlay_on(overlay_on),
        .overlay_color(overlay_color)
    );

    // Final pixel colour
    always @(*) begin
        color = original_pixel;

        // Aim indicator
        if (arrow_pixel)
            color = 9'b111_110_000;

        // Player
        if (player_circle) begin
            if (apy >= 4)
                color = 9'b000_000_111;
            else if (apx == 4 || apy == 3)
                color = 9'b111_111_111;
            else
                color = 9'b111_000_000;
        end

        // Puck
        if (puck_circle)
            color = 9'b000_000_000;

        // Goalie
        if (goalie_box) begin
            if (agy == 2 || agx == 3)
                color = 9'b111_111_111;
            else
                color = 9'b000_000_111;
        end

        // Scoreboard and center messages on top
        if (overlay_on)
            color = overlay_color;
    end

    // Three-state rendering FSM
    always @(posedge clock) begin
        if (!resetn) begin
            state <= S_READ;

            px <= 0;
            py <= 0;

            player_lx <= 80;
            player_ly <= 100;

            puck_lx <= 80;
            puck_ly <= 92;

            goalie_lx <= 80;
            goalie_ly <= 25;

            aim_snap <= 90;
        end
        else begin
            case (state)

                S_READ:
                    state <= S_DRAW;

                S_DRAW:
                    state <= S_NEXT;

                S_NEXT: begin
                    if (px == 159) begin
                        px <= 0;

                        if (py == 119) begin
                            py <= 0;

                            if (!freeze) begin
                                player_lx <= player_x[9:2];
                                player_ly <= player_y[8:2];

                                puck_lx <= puck_x[9:2];
                                puck_ly <= puck_y[8:2];

                                goalie_lx <= goalie_x[9:2];
                                goalie_ly <= goalie_y[8:2];

                                aim_snap <= aim;
                            end
                        end
                        else
                            py <= py + 1'b1;
                    end
                    else
                        px <= px + 1'b1;

                    state <= S_READ;
                end

                default:
                    state <= S_READ;
            endcase
        end
    end

endmodule
