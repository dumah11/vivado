library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Debouncer_tb is
end Debouncer_tb;

architecture Behavioral of Debouncer_tb is
  -- Component declaration for the Debouncer
  component Debouncer
    Port (
      clk           : in  std_logic;
      reset         : in  std_logic;
      async_pin     : in  std_logic;
      debounced_pin : out std_logic
    );
  end component;

  -- Testbench signals
  signal clk          : std_logic := '0';
  signal reset        : std_logic := '0';
  signal async_pin    : std_logic := '0';
  signal debounced_pin: std_logic;

  -- Clock Periods
  constant clk_period   : time := 5 ns;     -- 200 MHz clock (5 ns period)
  constant async_period : time := 100 ns;   -- 10 MHz clock (100 ns period)

begin
  -- Instantiate the Debouncer
  uut: Debouncer
    Port map (
      clk           => clk,
      reset         => reset,
      async_pin     => async_pin,
      debounced_pin => debounced_pin
    );

  -- Generate 200 MHz clock
  clk_process : process
  begin
    clk <= '0';
    wait for clk_period / 2;
    clk <= '1';
    wait for clk_period / 2;
  end process;

  -- Generate 10 MHz clock for async_pin
  async_pin_process : process
  begin
    async_pin <= '0';
    wait for async_period / 2;
    async_pin <= '1';
    wait for async_period / 2;
  end process;

  -- Test reset functionality
  reset_process : process
  begin
    reset <= '1';
    wait for 10 * clk_period;
    reset <= '0';
    wait;
  end process;
end Behavioral;
