----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 24.05.2024 17:59:42
-- Design Name: 
-- Module Name: RAM_m - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------



-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;



library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RAM_m is
    Port (
        address   : in  std_logic_vector(31 downto 0);
        data      : inout std_logic_vector(31 downto 0);
        we        : in  std_logic;  -- Write enable
        clk       : in  std_logic;  -- Clock signal for synchronous operation
        cs        : in  std_logic   -- Chip select
    );
end RAM_m;

architecture Behavioral of RAM_m is
    type ram_type is array (0 to 255) of std_logic_vector(31 downto 0);
    signal RAM_memory: ram_type;

begin
    -- Read and write process
    process(clk)
    begin
        if rising_edge(clk) then
            if cs = '1' then
                if we = '1' then
                    RAM_memory(to_integer(unsigned(address))) <= data;
                end if;
                data <= RAM_memory(to_integer(unsigned(address)));
            end if;
        end if;
    end process;
end Behavioral;

