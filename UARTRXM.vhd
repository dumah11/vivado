library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

-- UART Receiver Module Entity
entity UARTRXM is
    Port (
        rst         : in STD_LOGIC;          -- Reset input, active low
        uartclk     : in STD_LOGIC;          -- UART clock input for baud rate management
        rx          : in STD_LOGIC;          -- UART receive input
        rx_data     : out STD_LOGIC_VECTOR(7 downto 0); -- Output data received
        data_ready  : out STD_LOGIC          -- Signal to indicate data is ready
    );
end UARTRXM;

architecture Behavioral of UARTRXM is
    -- Internal signals
    signal baud_counter : integer := 0;
    signal baud_tick : std_logic := '0';
    constant CLOCK_DIVISOR : integer := 5208; -- Example for 9600 baud from 50 MHz clock
    signal bit_index : integer range 0 to 7 := 0;
    signal state : integer range 0 to 10 := 0; -- Includes IDLE and all bit states plus STOP_BIT

begin
    -- UART serial receive process with baud rate control
    process(rst, uartclk) 
    begin
        if rst = '0' then
            baud_counter <= 0;
            baud_tick <= '0';
            state <= 0; -- IDLE state
            rx_data <= (others => '0');
            data_ready <= '0';
        elsif rising_edge(uartclk) then
            -- Baud rate counter for consistent timing
            if baud_counter = CLOCK_DIVISOR - 1 then
                baud_counter <= 0;
                baud_tick <= '1'; -- Pulse to trigger state changes
            else
                baud_counter <= baud_counter + 1;
                baud_tick <= '0';
            end if;
            
            -- Handle state transitions based on baud_tick
            if baud_tick = '1' then
                case state is 
                    when 0 => -- IDLE
                        if rx = '0' then  -- Detect start bit (low)
                            state <= 1; -- Move to START_BIT (BIT0)
                        end if;
                    
                    when 1 to 8 => -- BIT0 to BIT7
                        -- Read each data bit into rx_data
                        rx_data(state - 1) <= rx;
                        if state = 8 then
                            state <= 9; -- Move to STOP_BIT
                        else
                            state <= state + 1; -- Move to next bit state
                        end if;
                    
                    when 9 => -- STOP_BIT
                        if rx = '1' then  -- Validate stop bit (high)
                            data_ready <= '1'; -- Indicate data is ready
                            state <= 0; -- Return to IDLE state
                        else
                            -- Error handling if stop bit is not high
                            state <= 0; -- Return to IDLE state
                        end if;
                        data_ready <= '0'; -- Reset data_ready after detection
                    
                    when others =>
                        state <= 0; -- Handle unexpected states by resetting to IDLE
                end case;
            end if;
        end if;
    end process;
end Behavioral;
