library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Edge_Detector is
  Port (
    clk            : in  std_logic;   -- Input clock (200 MHz)
    async_pin      : in  std_logic;   -- Asynchronous input pin to be sampled (50 MHz)
    edge_detected  : out std_logic    -- Output signal to show edge has been detected
  );
end Edge_Detector;

architecture Behavioral of Edge_Detector is
  signal sample_1, sample_2 : std_logic;  -- Signals for storing sampled values
begin
  -- Process to sample the asynchronous input pin twice using the clock
  process(clk)
  begin
    if rising_edge(clk) then
      sample_1 <= async_pin;       -- First flip-flop samples the async_pin
       sample_2 <= sample_1;  -- Second flip-flop samples the value of sample_1
    end if;
    
  end process;

  -- OR gate to detect if there was a rising edge or falling edge
  edge_detected <= (not sample_2 and sample_1) or (sample_2 and not sample_1);
end Behavioral;
