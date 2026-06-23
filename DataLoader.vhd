library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DataLoader is
    Port (
        clk       : in  std_logic;
        rst       : in  std_logic;
        address   : in  std_logic_vector(31 downto 0);  -- Computed memory address
        operation : in  std_logic_vector(2 downto 0);   -- Operation type (00=LW, 01=LH, 10=LB, 11=LHU)
        data_out  : out std_logic_vector(31 downto 0); -- Data loaded from memory
        mem_read  : in std_logic                      -- Memory read signal, changed to 'out'
    );
end DataLoader;

architecture Behavioral of DataLoader is
    -- Assuming external memory is connected and has an interface like below
    signal memory_data : std_logic_vector(31 downto 0);
    


begin
    process(clk, rst)
    begin
        if rst = '1' then
            data_out <= (others => '0');
 
        elsif rising_edge(clk) then
            if mem_read = '1' then  -- Corrected the syntax here, changed '<=' to '='
                case operation is
                    when "000" =>  -- Load Word
                        data_out <= memory_data;  -- Directly from memory
                    when "001" =>  -- Load Halfword
                data_out(15 downto 0) <= memory_data(15 downto 0);
                data_out(31 downto 16) <= (others => '0');
                    when "010" =>  -- Load Byte
                        data_out(7 downto 0) <= memory_data(7 downto 0);
                        data_out(31 downto 8) <= (others => '0');
                    when "011" =>  -- Load Half Unsigned
                      data_out(15 downto 0) <= memory_data(15 downto 0);
                        data_out(31 downto 16) <= (others => '0'); -- Zero fill the upper bits
                    when "100" =>
                    data_out(31 downto 24) <= memory_data(31 downto 24);
                    data_out(25 downto 0) <= (others => '0');
                    when others =>
                        data_out <= (others => '0');
                end case;
            end if;
        end if;
    end process;

end Behavioral;
