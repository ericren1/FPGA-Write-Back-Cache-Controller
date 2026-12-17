----------------------------------------------------------------------------------
-- top_level.vhd : COE758 Project #2 - Simple Video Game Processor (SVGP)
-- Target: Xilinx Spartan-3E (lab board), VGA 640x480 @ 60 Hz
--
-- Port names match the pin list in the project handout, so mapping.ucf is
-- a straight copy of it.
--
--   SW0 = blue (left) player up      SW1 = blue (left) player down
--   SW2 = pink (right) player up     SW3 = pink (right) player down
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.game_pkg.all;

entity top_level is
  port (
    clk     : in  std_logic;                      -- 50 MHz board clock
    SW0     : in  std_logic;
    SW1     : in  std_logic;
    SW2     : in  std_logic;
    SW3     : in  std_logic;
    H       : out std_logic;                      -- HSync
    V       : out std_logic;                      -- VSync
    DAC_CLK : out std_logic;                      -- 25 MHz pixel clock to video DAC
    Rout    : out std_logic_vector(7 downto 0);
    Gout    : out std_logic_vector(7 downto 0);
    Bout    : out std_logic_vector(7 downto 0)
  );
end top_level;

architecture structural of top_level is

  signal clk_25     : std_logic;
  signal h_count    : integer range 0 to H_TOTAL - 1;
  signal v_count    : integer range 0 to V_TOTAL - 1;
  signal h_sync     : std_logic;
  signal v_sync     : std_logic;
  signal frame_tick : std_logic;
  signal lpad_y     : integer range 0 to V_ACTIVE;
  signal rpad_y     : integer range 0 to V_ACTIVE;
  signal ball_x     : integer range BALL_X_MIN to BALL_X_MAX;
  signal ball_y     : integer range 0 to V_ACTIVE;
  signal ball_out   : std_logic;
  signal red, green, blue : std_logic_vector(7 downto 0);

  -- ======== OPTIONAL ChipScope (for HSync/VSync timing diagrams) ========
  -- Step 9 of the guide. Uncomment these declarations AND the two
  -- instances near the bottom after generating icon and ila in Core Generator.
  --
  -- component icon
  --   port ( CONTROL0 : inout std_logic_vector(35 downto 0) );
  -- end component;
  --
  -- component ila
  --   port ( CONTROL : inout std_logic_vector(35 downto 0);
  --          CLK     : in    std_logic;
  --          DATA    : in    std_logic_vector(31 downto 0);
  --          TRIG0   : in    std_logic_vector(7 downto 0) );
  -- end component;
  --
  -- signal control0 : std_logic_vector(35 downto 0);
  -- signal ila_data : std_logic_vector(31 downto 0);
  -- signal ila_trig : std_logic_vector(7 downto 0);
  -- =====================================================================

begin

  u_clk : entity work.clock_divider
    port map (
      clk_50 => clk,
      clk_25 => clk_25
    );

  u_timing : entity work.vga_timing
    port map (
      clk        => clk_25,
      h_count    => h_count,
      v_count    => v_count,
      h_sync     => h_sync,
      v_sync     => v_sync,
      frame_tick => frame_tick
    );

  u_paddles : entity work.paddles
    port map (
      clk        => clk_25,
      frame_tick => frame_tick,
      left_up    => SW0,
      left_down  => SW1,
      right_up   => SW2,
      right_down => SW3,
      lpad_y     => lpad_y,
      rpad_y     => rpad_y
    );

  u_ball : entity work.ball
    port map (
      clk        => clk_25,
      frame_tick => frame_tick,
      lpad_y     => lpad_y,
      rpad_y     => rpad_y,
      ball_x     => ball_x,
      ball_y     => ball_y,
      ball_out   => ball_out
    );

  u_render : entity work.vga_renderer
    port map (
      clk      => clk_25,
      h_count  => h_count,
      v_count  => v_count,
      ball_x   => ball_x,
      ball_y   => ball_y,
      ball_out => ball_out,
      lpad_y   => lpad_y,
      rpad_y   => rpad_y,
      red      => red,
      green    => green,
      blue     => blue
    );

  -- outputs
  H       <= h_sync;
  V       <= v_sync;
  DAC_CLK <= clk_25;
  Rout    <= red;
  Gout    <= green;
  Bout    <= blue;

  -- ======== OPTIONAL ChipScope instances (see Step 9 of the guide) ======
  -- u_icon : icon
  --   port map ( CONTROL0 => control0 );
  --
  -- u_ila : ila
  --   port map ( CONTROL => control0,
  --              CLK     => clk_25,       -- 1 sample per pixel: 4096 samples = 164 us
  --              DATA    => ila_data,
  --              TRIG0   => ila_trig );
  --
  -- ila_data(0)            <= clk_25;
  -- ila_data(1)            <= h_sync;
  -- ila_data(2)            <= v_sync;
  -- ila_data(3)            <= frame_tick;
  -- ila_data(4)            <= ball_out;
  -- ila_data(7 downto 5)   <= (others => '0');
  -- ila_data(15 downto 8)  <= red;
  -- ila_data(23 downto 16) <= green;
  -- ila_data(31 downto 24) <= blue;
  --
  -- ila_trig(0)            <= h_sync;
  -- ila_trig(1)            <= v_sync;
  -- ila_trig(7 downto 2)   <= (others => '0');
  -- =====================================================================

end structural;
