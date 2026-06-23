library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RBmodel is
    port(
        ce      : in std_logic;
        rwr     : in std_logic;
        rd      : in std_logic_vector(4 downto 0);
        rs1     : in std_logic_vector(4 downto 0);
        rs2     : in std_logic_vector(4 downto 0);
        rs1D    : out std_logic_vector(31 downto 0);
        rs2D    : out std_logic_vector(31 downto 0);
        WBData  : in std_logic_vector(31 downto 0);
        rst     : in std_logic;
        clk     : in std_logic
    );
end entity RBmodel;

architecture Behavioural of RBmodel is 
    type Register_Array is array (0 to 31) of std_logic_vector(31 downto 0);
    signal CSArray : Register_Array;
    signal NSArray : Register_Array;

begin

process(clk, rst)
begin
    if rst = '1' then
        for i in CSArray'range loop
            CSArray(i) <= (others => '0');
        end loop;
    elsif rising_edge(clk) then
        if ce = '1' and rwr = '1' and rd /= "00000" then
            NSArray(to_integer(unsigned(rd))) <= WBData; -- Perform the write operation
        else 
            NSArray <= CSArray; -- Default behavior to propagate CSArray
        end if;

        CSArray <= NSArray; -- Update CSArray at every clock cycle
    end if;
end process;

-- Assigning data to output ports, read from CSArray
rs1D <= CSArray(to_integer(unsigned(rs1)));
rs2D <= CSArray(to_integer(unsigned(rs2)));

end Behavioural;



