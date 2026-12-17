----------------------------------------------------------------------------------
-- COE758 Project #2 - Simple Video Game Processor (SVGP)
-- game_pkg.vhd : all VGA timing parameters and screen geometry in one place.
-- Change numbers here, not inside the other files.
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package game_pkg is

  ---------------------------------------------------------------------------
  -- VGA 640x480 @ 60 Hz, 25 MHz pixel clock (Tables I and II of the handout)
  ---------------------------------------------------------------------------
  constant H_ACTIVE : integer := 640;   -- visible pixels per line
  constant H_FP     : integer := 16;    -- front porch
  constant H_PULSE   : integer := 96;    -- sync pulse
  constant H_BP     : integer := 48;    -- back porch
  constant H_TOTAL  : integer := 800;   -- whole line

  constant V_ACTIVE : integer := 480;   -- visible lines per frame
  constant V_FP     : integer := 10;
  constant V_PULSE   : integer := 2;
  constant V_BP     : integer := 33;
  constant V_TOTAL  : integer := 525;   -- whole frame

  -- Level of HSync/VSync DURING the sync pulse.
  -- The 640x480 standard uses '0' (negative polarity).
  -- If the lab monitor shows "no signal" or a shifted picture, try '1'.
  constant SYNC_ACTIVE : std_logic := '0';

  ---------------------------------------------------------------------------
  -- Game field (see Figure 1 of the handout)
  ---------------------------------------------------------------------------
  constant MARGIN : integer := 20;   -- green strip outside the white border
  constant BORDER : integer := 10;   -- white border thickness

  -- inside edges of the white border = the area the ball bounces in
  constant FIELD_LEFT   : integer := MARGIN + BORDER;              -- 30
  constant FIELD_RIGHT  : integer := H_ACTIVE - MARGIN - BORDER;   -- 610
  constant FIELD_TOP    : integer := MARGIN + BORDER;              -- 30
  constant FIELD_BOTTOM : integer := V_ACTIVE - MARGIN - BORDER;   -- 450

  -- the "gates" (openings) in the left and right borders
  constant GATE_TOP    : integer := 160;
  constant GATE_BOTTOM : integer := 320;

  -- dashed centre line
  constant CENTER_X : integer := H_ACTIVE / 2;   -- 320
  constant CENTER_W : integer := 4;               -- line width in pixels

  ---------------------------------------------------------------------------
  -- Players (paddles)
  ---------------------------------------------------------------------------
  constant PAD_W       : integer := 10;
  constant PAD_H       : integer := 80;
  constant PAD_SPEED   : integer := 3;                          -- pixels per frame
  constant LPAD_X      : integer := FIELD_LEFT + 20;            -- 50  (left edge of blue player)
  constant RPAD_X      : integer := FIELD_RIGHT - 20 - PAD_W;   -- 580 (left edge of pink player)
  constant PAD_Y_MIN   : integer := FIELD_TOP;                  -- 30
  constant PAD_Y_MAX   : integer := FIELD_BOTTOM - PAD_H;       -- 370
  constant PAD_Y_START : integer := (V_ACTIVE - PAD_H) / 2;     -- 200

  ---------------------------------------------------------------------------
  -- Ball
  ---------------------------------------------------------------------------
  constant BALL_SIZE    : integer := 10;
  constant BALL_SPEED_X : integer := 2;                          -- pixels per frame
  constant BALL_SPEED_Y : integer := 2;
  constant BALL_X_START : integer := (H_ACTIVE - BALL_SIZE) / 2; -- 315 (centre of field)
  constant BALL_Y_START : integer := (V_ACTIVE - BALL_SIZE) / 2; -- 235
  constant BALL_X_MIN   : integer := -16;              -- ball may leave the screen
  constant BALL_X_MAX   : integer := H_ACTIVE + 16;    -- after passing a gate

end package game_pkg;
