----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 31.05.2024 00:49:01
-- Design Name: 
-- Module Name: DToM - Behavioral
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


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;
------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.05.2024 15:26:13
-- Design Name: 
-- Module Name: DataTransferModule_tb - Behavioral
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


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DataTransferModule_tb is
    Port (
        clk        : in std_logic;
        rst        : in std_logic;
        data       : in std_logic_vector(31 downto 0); -- rs2D, data to be stored
        address    : in std_logic_vector(31 downto 0); -- ALUOut, address for the data
        operation  : in std_logic_vector(1 downto 0);  -- Operation selector (00=SW, 01=SH, 10=SB)
        mem_write  : out std_logic                    -- Write enable signal for memory
    );
end DataTransferModule_tb;

architecture Behavioral of DataTransferModule_tb is
 signal memory_data : inout std_logic_vector(31 downto 0);
  signal memory_address : out std_logic_vector(31 downto 0);
    signal memory_we : out std_logic;

begin
    process(clk, rst)
    begin
        if rst = '1' then
            mem_write <= '0';
            -- Reset other outputs as necessary
        elsif rising_edge(clk) then
            case operation is
                when "00" => -- Store Word
                    -- memory_address <= address;
                    -- memory_data <= data;
                    mem_write <= '1';
                when "01" => -- Store Halfword
                    -- memory_address <= address;
                    -- memory_data(15 downto 0) <= data(15 downto 0);
                    mem_write <= '1';
                when "10" => -- Store Byte
                    -- memory_address <= address;
                    -- memory_data(7 downto 0) <= data(7 downto 0);
                    mem_write <= '1';
                when others =>
                    mem_write <= '0';
            end case;
        end if;
    end process;

end Behavioral;
