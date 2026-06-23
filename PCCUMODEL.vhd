library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL; 

entity PCCUMODEL is
    port (
        load      : in  std_logic;
        loadDat   : in  std_logic_vector(31 downto 0);
        ce        : in  std_logic;
        clk       : in  std_logic;
        rst       : in  std_logic;  -- Reset signal added as it's used in the process.
        count     : out std_logic_vector(31 downto 0);
        countplus4: out std_logic_vector(31 downto 0)
    );
end entity PCCUMODEL;

architecture Behavior of PCCUMODEL is
    type Register_Array is array(0 to 31) of std_logic_vector(31 downto 0);
    signal CSArray : Register_Array;
    signal NSArray : Register_Array;
begin
    process(clk, rst)
        variable i : integer;
    begin
        if rst = '1' then
            -- Reset condition: Reset all entries in CSArray
            for i in CSArray'range loop
                CSArray(i) <= (others => '0');
            end loop;
        elsif rising_edge(clk) then
            -- Logic that executes on the rising edge of the clock
            if ce = '1' then
                if load = '1' then
                    -- Load new data into NSArray
                    for i in NSArray'range loop
                        NSArray(i) <= loadDat;
                    end loop;
                    CSArray <= NSArray;
                elsif load = '0' then
                    -- Increment CSArray entries by 4
                    for i in CSArray'range loop
                        CSArray(i) <= std_logic_vector(unsigned(CSArray(i)) + 4);
                    end loop;
                end if;
            else
                -- Maintain current state in CSArray when CE is low
                NSArray <= CSArray;
            end if;
        end if;
    end process;

    -- Output assignments
    count <= CSArray(0);
    countplus4 <= std_logic_vector(unsigned(CSArray(0)) + 4);
end architecture Behavior;


