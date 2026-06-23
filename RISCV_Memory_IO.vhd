library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RISCV_Memory_IO is
    Port (
        clk         : in std_logic;
        rst         : in std_logic;
        addr        : in std_logic_vector(31 downto 0);
        data_in     : in std_logic_vector(31 downto 0);
        data_out    : inout std_logic_vector(31 downto 0); -- data_out remains inout if needed for bidirectional I/O
        we          : in std_logic;  -- Write enable
        io_data_out : inout std_logic_vector(31 downto 0); -- Changed to inout for bidirectional GPIO
        io_we       : in std_logic;  -- I/O Write Enable
        io_re       : in std_logic   -- I/O Read Enable (new signal)
    );
end RISCV_Memory_IO;

architecture Behavioral of RISCV_Memory_IO is
    signal is_io     : std_logic;
    signal io_rd     : std_logic;  -- Signal to indicate I/O read operation
    signal mem_data_out : std_logic_vector(31 downto 0);
begin
    -- Address Decoder Logic
    process(addr)
    begin
        if addr >= x"30000" and addr <= x"30008" then
            is_io <= '1';
        else
            is_io <= '0';
        end if;
    end process;

    -- Memory and I/O Data Routing
    process(clk, rst)
    begin
        if rst = '1' then
            data_out <= (others => 'Z');  -- High impedance when not used
            io_data_out <= (others => 'Z');
         
        elsif rising_edge(clk) then
            if we = '1' then
                if is_io = '1' then
                    if io_we = '1' then
                        io_data_out <= data_in;
                    end if;
                else
                    data_out <= data_in; -- Writing to memory
                end if;
            else
                if is_io = '1' then
                    if io_we = '0' then
                        data_out <= io_data_out; -- Reading from I/O
                    end if;
                else
                    data_out <= mem_data_out; -- Reading from memory
                end if;
            end if;
        end if;
    end process;
end Behavioral;
