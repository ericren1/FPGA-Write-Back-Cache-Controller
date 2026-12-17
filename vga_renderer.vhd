----------------------------------------------------------------------------------
-- vga_renderer.vhd : decides the colour of every pixel.
--
-- Priority (top wins): blanking -> ball -> blue player -> pink player
--                      -> white border -> black centre line -> green field
--
-- Colours are 8 bits per channel for the video DAC.
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.game_pkg.all;

entity vga_renderer is
  port (
    clk      : in  std_logic;
    h_count  : in  integer range 0 to H_TOTAL - 1;
    v_count  : in  integer range 0 to V_TOTAL - 1;
    ball_x   : in  integer range BALL_X_MIN to BALL_X_MAX;
    ball_y   : in  integer range 0 to V_ACTIVE;
    ball_out : in  std_logic;
    lpad_y   : in  integer range 0 to V_ACTIVE;
    rpad_y   : in  integer range 0 to V_ACTIVE;
    red      : out std_logic_vector(7 downto 0);
    green    : out std_logic_vector(7 downto 0);
    blue     : out std_logic_vector(7 downto 0)
  );
end vga_renderer;

architecture rtl of vga_renderer is
  signal ball_on, lpad_on, rpad_on, border_on, center_on : boolean;
  signal y_vec : unsigned(9 downto 0);
begin

  y_vec <= to_unsigned(v_count, 10);

  -- ball square
  ball_on <= (h_count >= ball_x) and (h_count < ball_x + BALL_SIZE) and
             (v_count >= ball_y) and (v_count < ball_y + BALL_SIZE);

  -- players
  lpad_on <= (h_count >= LPAD_X) and (h_count < LPAD_X + PAD_W) and
             (v_count >= lpad_y) and (v_count < lpad_y + PAD_H);
  rpad_on <= (h_count >= RPAD_X) and (h_count < RPAD_X + PAD_W) and
             (v_count >= rpad_y) and (v_count < rpad_y + PAD_H);

  -- white border: top, bottom, and left/right sides with the gates cut out
  border_on <=
    -- top bar
    ((v_count >= MARGIN) and (v_count < FIELD_TOP) and
     (h_count >= MARGIN) and (h_count < H_ACTIVE - MARGIN))
    or
    -- bottom bar
    ((v_count >= FIELD_BOTTOM) and (v_count < V_ACTIVE - MARGIN) and
     (h_count >= MARGIN) and (h_count < H_ACTIVE - MARGIN))
    or
    -- left bar (minus gate)
    ((h_count >= MARGIN) and (h_count < FIELD_LEFT) and
     (v_count >= MARGIN) and (v_count < V_ACTIVE - MARGIN) and
     not ((v_count >= GATE_TOP) and (v_count < GATE_BOTTOM)))
    or
    -- right bar (minus gate)
    ((h_count >= FIELD_RIGHT) and (h_count < H_ACTIVE - MARGIN) and
     (v_count >= MARGIN) and (v_count < V_ACTIVE - MARGIN) and
     not ((v_count >= GATE_TOP) and (v_count < GATE_BOTTOM)));

  -- dashed centre line: 16 lines on, 16 lines off (bit 4 of the line number)
  center_on <= (h_count >= CENTER_X - CENTER_W / 2) and
               (h_count < CENTER_X + CENTER_W / 2) and
               (v_count >= FIELD_TOP) and (v_count < FIELD_BOTTOM) and
               (y_vec(4) = '0');

  process (clk)
  begin
    if rising_edge(clk) then
      if (h_count >= H_ACTIVE) or (v_count >= V_ACTIVE) then
        -- blanking interval: RGB must be black
        red <= x"00"; green <= x"00"; blue <= x"00";
      elsif ball_on then
        if ball_out = '1' then
          red <= x"FF"; green <= x"00"; blue <= x"00";   -- red (passed a gate)
        else
          red <= x"FF"; green <= x"FF"; blue <= x"00";   -- yellow
        end if;
      elsif lpad_on then
        red <= x"00"; green <= x"00"; blue <= x"FF";     -- blue player
      elsif rpad_on then
        red <= x"FF"; green <= x"00"; blue <= x"FF";     -- pink player
      elsif border_on then
        red <= x"FF"; green <= x"FF"; blue <= x"FF";     -- white border
      elsif center_on then
        red <= x"00"; green <= x"00"; blue <= x"00";     -- black centre line
      else
        red <= x"00"; green <= x"FF"; blue <= x"00";     -- green field
      end if;
    end if;
  end process;

end rtl;
