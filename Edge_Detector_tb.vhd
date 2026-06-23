library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Edge_Detector_tb is
end Edge_Detector_tb;

architecture Behavioral of Edge_Detector_tb is
  -- Component declaration for the Edge Detector
  component Edge_Detector
    Port (
      clk            : in  std_logic;
      async_pin      : in  std_logic;
      edge_detected  : out std_logic
    );
  end component;

  -- Testbench Signals
  signal clk          : std_logic := '0';
  signal async_pin    : std_logic := '0';
  signal edge_detected: std_logic;

  -- Clock Periods
  constant clk_period      : time := 5 ns;     -- 200 MHz clock (5 ns period)
  constant async_period    : time := 20 ns;    -- 50 MHz clock (20 ns period)

begin
  -- Instantiate the Edge Detector
  uut: Edge_Detector
    Port map (
      clk          => clk,
      async_pin    => async_pin,
      edge_detected => edge_detected
    );

  -- Clock Process for 200 MHz clock
  clk_process : process
  begin
    clk <= '0';
    wait for clk_period / 2;
    clk <= '1';
    wait for clk_period / 2;
  end process;

  -- Clock Process for Async Pin (50 MHz)
  async_pin_process : process
  begin
    async_pin <= '0';
    wait for async_period / 2;
    async_pin <= '1';
    wait for async_period / 2;
  end process;

end Behavioral;
