library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Debouncer is
  Port (
    clk           : in  std_logic;   -- 200 MHz Clock signal
    reset         : in  std_logic;   -- Reset signal
    async_pin     : in  std_logic;   -- Asynchronous input pin to debounce (10 MHz)
    debounced_pin : out std_logic    -- Debounced stable output signal
  );
end Debouncer;

architecture Behavioral of Debouncer is
  constant debounce_time : integer := 7;         -- Number of stable cycles needed
  signal counter         : integer range 0 to debounce_time := 0; -- Stability counter
  signal stable_signal   : std_logic := '0';     -- Stable value of async_pin
  signal sampled_signal  : std_logic := '0';     -- Sampled value of async_pin
  signal csr             : std_logic := '0';     -- Control status register to indicate debounce state

begin
  -- Process to sample the async_pin and debounce it
  process(clk, reset)
  begin
    if reset = '1' then
      -- Reset the debounced signal, counter, and CSR
      stable_signal <= '0';
      counter <= 0;
      csr <= '0';
    elsif rising_edge(clk) then
      -- Sample the async_pin at each clock cycle
      sampled_signal <= async_pin;

      -- Check if sampled input is stable
      if sampled_signal = async_pin then
        -- If stable, increment the counter
        if counter < debounce_time then
          counter <= counter + 1;
        else
          -- If stable for debounce_time cycles, update CSR and stable signal
          csr <= '1';
          stable_signal <= sampled_signal;
        end if;
      else
        -- If the input is unstable, reset the counter and CSR
        counter <= 0;
        csr <= '0';
      end if;
    end if;
  end process;

  -- Assign debounced output based on stable signal
  debounced_pin <= stable_signal;
end Behavioral;

