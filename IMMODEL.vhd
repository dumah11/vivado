----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 17.05.2024 14:59:01
-- Design Name: 
-- Module Name: IMMODEL - Behavioral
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

-- Entity declaration
entity IMMODEL is
    Port(
        PC : in std_logic_vector(31 downto 0);
        instruction : out std_logic_vector(31 downto 0)
    );
end entity IMMODEL;

architecture Combinational of IMMODEL is
    -- Type declaration for an array of 128 32-bit wide elements
    type array128x32 is array (0 to 127) of std_logic_vector(31 downto 0);

    -- Signal declaration using the new type
    signal CSArray : array128x32 :=
    (
        0  => X"ccccd537",  1  => X"00100593",  2  => X"00200613",  3  => X"00300693", 
        4  => X"00400713",  5  => X"00c507b3",  6  => X"40b787b3",  7  => X"00f72023",
        8  => X"00072803",  9  => X"0000006f", 10 => X"00000000", -- And so on
        127 => X"00000000",
        others => X"00000000" -- Default value for all other locations
    );

begin
    -- Assigning the instruction based on the PC value
    -- Using bits 8 to 2 of PC as an index to fetch the instruction
    instruction <= CSArray(to_integer(unsigned(PC(8 downto 2))));
end architecture Combinational;
