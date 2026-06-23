----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 24.05.2024 18:05:12
-- Design Name: 
-- Module Name: ROM_m - Behavioral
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
entity ROM_m is
    Port (
        address : in  std_logic_vector(31 downto 0); -- Address bus width depends on ROM size
        clk     : in  std_logic;                   -- Clock signal for synchronous read
        data    : out std_logic_vector(31 downto 0) -- Data bus width
    );
end ROM_m;

architecture Behavioral of ROM_m is
    -- ROM content initialization
    type memory_type is array (0 to 255) of std_logic_vector(31 downto 0); -- Adjust size as needed
    constant ROM_content: memory_type := (
      0 => "00000000000000000000000000000001",
1 => "00000000000000000000000000000010",
        -- Initialize other values as necessary
        others => (others => '0')
    );

begin
    -- Synchronous read process
    process(clk)
    begin
        if rising_edge(clk) then
            data <= ROM_content(to_integer(unsigned(address)));
        end if;
    end process;
end Behavioral;

