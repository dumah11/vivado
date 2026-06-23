-- FIFO.vhd: Implementation of FIFO

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FIFO_model is 
    generic (
        DATA_WIDTH : integer := 8;
        DEPTH      : integer := 512
    );
    port (
        clk        : in  std_logic;
        reset      : in  std_logic;
        write_en   : in  std_logic;
        read_en    : in  std_logic;
        write_data : in  std_logic_vector(DATA_WIDTH-1 downto 0);
        read_data  : out std_logic_vector(DATA_WIDTH-1 downto 0);
        full       : out std_logic;
        empty      : out std_logic
    );
end FIFO_model;

architecture Behavioral of FIFO_model is
    type memory_array is array (0 to DEPTH-1) of std_logic_vector(DATA_WIDTH-1 downto 0);
    signal memory       : memory_array;
    signal write_pointer : integer range 0 to DEPTH-1 := 0;
    signal read_pointer  : integer range 0 to DEPTH-1 := 0;
    signal count         : integer range 0 to DEPTH := 0;
    signal full_int      : std_logic; -- Internal signal for full
    signal empty_int     : std_logic; -- Internal signal for empty
   
begin

 process(clk, reset)
begin
    if reset = '1' then
        -- On reset, initialize all signals
        empty_int <= '1'; -- FIFO is empty after reset
        full_int <= '0';  -- FIFO is not full after reset
        count <= 0;       -- FIFO count is 0 after reset
        write_pointer <= 0;
        read_pointer <= 0;
    elsif rising_edge(clk) then
        -- Simultaneous Read and Write Operation
        if write_en = '1' and read_en = '1' then
            memory(write_pointer) <= write_data; -- Write data into memory
            write_pointer <= (write_pointer + 1) mod DEPTH; -- Increment write pointer
            read_data <= memory(read_pointer); -- Read data from memory
            read_pointer <= (read_pointer + 1) mod DEPTH; -- Increment read pointer
            -- Count remains unchanged
        elsif write_en = '1' and full_int = '0' then
            -- Write Operation (only if no simultaneous read/write)
            memory(write_pointer) <= write_data; -- Write data into memory
            write_pointer <= (write_pointer + 1) mod DEPTH; -- Increment write pointer
            count <= count + 1; -- Increase count
        elsif read_en = '1' and empty_int = '0' then
            -- Read Operation (only if no simultaneous read/write)
            read_data <= memory(read_pointer); -- Read data from memory
            read_pointer <= (read_pointer + 1) mod DEPTH; -- Increment read pointer
            count <= count - 1; -- Decrease count
        end if; 

        -- Update Empty Flag
        if count = 0 and write_en = '1' then
            empty_int <= '0'; -- Write operation makes FIFO non-empty
        elsif count = 0 and read_en = '1' and write_en = '0' then
            empty_int <= '1'; -- Read operation makes FIFO empty
            elsif count = 0 and read_en = '0' and write_en = '0' then
            empty_int <= '1';
        else
            empty_int <= '0'; -- Default: FIFO is not empty
        end if;

        -- Update Full Flag
        if count = DEPTH then
            full_int <= '1'; -- FIFO is full
          
        else
            full_int <= '0'; -- FIFO is not full
        end if;
          full <= full_int;
    empty <= empty_int; 
    end if;
end process;

end Behavioral;
