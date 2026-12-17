----------------------------------------------------------------------------------
-- paddles.vhd : vertical position of the two players, moved by the switches.
--   up switch ON  -> player moves up   (PAD_SPEED pixels per frame)
--   down switch ON -> player moves down
--   both ON or both OFF -> player stays still
-- Players stop at the inside of the top and bottom white borders.
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.game_pkg.all;

entity paddles is
  port (
    clk        : in  std_logic;
    frame_tick : in  std_logic;
    left_up    : in  std_logic;
    left_down  : in  std_logic;
    right_up   : in  std_logic;
    right_down : in  std_logic;
    lpad_y     : out integer range 0 to V_ACTIVE;   -- top edge of blue player
    rpad_y     : out integer range 0 to V_ACTIVE    -- top edge of pink player
  );
end paddles;

architecture rtl of paddles is
  -- two flip-flops per switch: switches are not synchronous to the clock
  signal sw_meta : std_logic_vector(3 downto 0) := (others => '0');
  signal sw_sync : std_logic_vector(3 downto 0) := (others => '0');
  signal ly      : integer range 0 to V_ACTIVE := PAD_Y_START;
  signal ry      : integer range 0 to V_ACTIVE := PAD_Y_START;
begin

  process (clk)
  begin
    if rising_edge(clk) then
      sw_meta <= right_down & right_up & left_down & left_up;
      sw_sync <= sw_meta;

      if frame_tick = '1' then
        -- left (blue) player: bit 0 = up, bit 1 = down
        if sw_sync(0) = '1' and sw_sync(1) = '0' then
          if ly <= PAD_Y_MIN + PAD_SPEED then
            ly <= PAD_Y_MIN;
          else
            ly <= ly - PAD_SPEED;
          end if;
        elsif sw_sync(1) = '1' and sw_sync(0) = '0' then
          if ly >= PAD_Y_MAX - PAD_SPEED then
            ly <= PAD_Y_MAX;
          else
            ly <= ly + PAD_SPEED;
          end if;
        end if;

        -- right (pink) player: bit 2 = up, bit 3 = down
        if sw_sync(2) = '1' and sw_sync(3) = '0' then
          if ry <= PAD_Y_MIN + PAD_SPEED then
            ry <= PAD_Y_MIN;
          else
            ry <= ry - PAD_SPEED;
          end if;
        elsif sw_sync(3) = '1' and sw_sync(2) = '0' then
          if ry >= PAD_Y_MAX - PAD_SPEED then
            ry <= PAD_Y_MAX;
          else
            ry <= ry + PAD_SPEED;
          end if;
        end if;
      end if;
    end if;
  end process;

  lpad_y <= ly;
  rpad_y <= ry;

end rtl;
