----------------------------------------------------------------------------------
-- ball.vhd : ball position and behaviour, updated once per frame.
--
--  * Bounces (+/-90 degrees) off the white borders and off the front face
--    of each player.
--  * If it reaches the left or right border while lined up with a gate,
--    it is "out": it turns red (ball_out = '1'), keeps flying straight
--    through the gate and disappears off the screen.
--  * Once it is completely off the screen it re-appears, yellow, in the
--    centre of the field and is served toward the other side.
--
-- ball_x / ball_y are the top-left corner of the BALL_SIZE x BALL_SIZE square.
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.game_pkg.all;

entity ball is
  port (
    clk        : in  std_logic;
    frame_tick : in  std_logic;
    lpad_y     : in  integer range 0 to V_ACTIVE;
    rpad_y     : in  integer range 0 to V_ACTIVE;
    ball_x     : out integer range BALL_X_MIN to BALL_X_MAX;
    ball_y     : out integer range 0 to V_ACTIVE;
    ball_out   : out std_logic                        -- '1' = passed a gate (draw red)
  );
end ball;

architecture rtl of ball is
  signal bx    : integer range BALL_X_MIN to BALL_X_MAX := BALL_X_START;
  signal by    : integer range 0 to V_ACTIVE           := BALL_Y_START;
  signal dx    : std_logic := '1';   -- '1' = moving right, '0' = moving left
  signal dy    : std_logic := '1';   -- '1' = moving down,  '0' = moving up
  signal out_s : std_logic := '0';
begin

  process (clk)
    variable nx      : integer range BALL_X_MIN - BALL_SPEED_X to BALL_X_MAX + BALL_SPEED_X;
    variable ny      : integer range -BALL_SPEED_Y to V_ACTIVE + BALL_SPEED_Y;
    variable in_gate : boolean;
    variable hit_l   : boolean;
    variable hit_r   : boolean;
  begin
    if rising_edge(clk) then
      if frame_tick = '1' then

        -- is the ball lined up with the gate openings?
        in_gate := (by >= GATE_TOP) and (by + BALL_SIZE <= GATE_BOTTOM);
        -- is the ball vertically overlapping each player?
        hit_l   := (by + BALL_SIZE > lpad_y) and (by < lpad_y + PAD_H);
        hit_r   := (by + BALL_SIZE > rpad_y) and (by < rpad_y + PAD_H);

        if out_s = '1' then
          ------------------------------------------------------------------
          -- ball is out: fly straight off the screen, then re-serve
          ------------------------------------------------------------------
          if dx = '0' then
            nx := bx - BALL_SPEED_X;
            if nx + BALL_SIZE <= 0 then          -- fully gone off the left
              bx    <= BALL_X_START;
              by    <= BALL_Y_START;
              out_s <= '0';
              dx    <= '1';                      -- serve toward the right
            else
              bx <= nx;
            end if;
          else
            nx := bx + BALL_SPEED_X;
            if nx >= H_ACTIVE then               -- fully gone off the right
              bx    <= BALL_X_START;
              by    <= BALL_Y_START;
              out_s <= '0';
              dx    <= '0';                      -- serve toward the left
            else
              bx <= nx;
            end if;
          end if;

        else
          ------------------------------------------------------------------
          -- horizontal motion
          ------------------------------------------------------------------
          if dx = '0' then                       -- moving left
            nx := bx - BALL_SPEED_X;
            if (nx <= LPAD_X + PAD_W) and (bx >= LPAD_X + PAD_W) and hit_l then
              bx <= LPAD_X + PAD_W;              -- hit the blue player's face
              dx <= '1';
            elsif nx <= FIELD_LEFT then
              if in_gate then
                bx    <= nx;                     -- through the left gate
                out_s <= '1';
              else
                bx <= FIELD_LEFT;                -- bounce off left border
                dx <= '1';
              end if;
            else
              bx <= nx;
            end if;
          else                                   -- moving right
            nx := bx + BALL_SPEED_X;
            if (nx + BALL_SIZE >= RPAD_X) and (bx + BALL_SIZE <= RPAD_X) and hit_r then
              bx <= RPAD_X - BALL_SIZE;          -- hit the pink player's face
              dx <= '0';
            elsif nx + BALL_SIZE >= FIELD_RIGHT then
              if in_gate then
                bx    <= nx;                     -- through the right gate
                out_s <= '1';
              else
                bx <= FIELD_RIGHT - BALL_SIZE;   -- bounce off right border
                dx <= '0';
              end if;
            else
              bx <= nx;
            end if;
          end if;

          ------------------------------------------------------------------
          -- vertical motion (frozen while the ball is out, so it leaves
          -- through the gate without crossing the white border)
          ------------------------------------------------------------------
          if dy = '1' then                       -- moving down
            ny := by + BALL_SPEED_Y;
            if ny + BALL_SIZE >= FIELD_BOTTOM then
              by <= FIELD_BOTTOM - BALL_SIZE;
              dy <= '0';
            else
              by <= ny;
            end if;
          else                                   -- moving up
            ny := by - BALL_SPEED_Y;
            if ny <= FIELD_TOP then
              by <= FIELD_TOP;
              dy <= '1';
            else
              by <= ny;
            end if;
          end if;
        end if;

      end if;
    end if;
  end process;

  ball_x   <= bx;
  ball_y   <= by;
  ball_out <= out_s;

end rtl;
