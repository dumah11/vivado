library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity WBModel is
    port (
        selWBDat : in std_logic_vector(1 downto 0);
        ALUOUT   : in std_logic_vector(31 downto 0);
        DFRM     : in std_logic_vector(31 downto 0);
        selMToWB : in std_logic_vector(2 downto 0);
        PCPlus4  : in std_logic_vector(31 downto 0);
        WBData   : out std_logic_vector(31 downto 0)
    );
end entity WBModel;

architecture combinational of WBModel is
begin
    process(selWBDat, selMToWB, ALUOUT, DFRM, PCPlus4)
    begin
        -- Default assignment to handle cases not explicitly defined
        WBData <= (others => '0');

        case selWBDat is
            when "00" =>
                -- Applying additional check based on selMToWB
                if selMToWB = "000" then
                    WBData <= ALUOUT;
                -- Default if condition not met
                end if;

            when "11" => if selMToWB = "111" then
                
                    WBData <= ALUOUT;
end if;

            when "10" => if selMToWB = "010" then
                WBData <= PCPlus4;  
                      
end if;

            when "01" =>
             if selMToWB = "001" then
                  
                WBData <= DFRM; 
                     
end if;

            when others =>
                WBData <= (others => '0');
        end case;
    end process;
end architecture combinational;

