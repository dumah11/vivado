library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL; -- Uncommented for arithmetic operations using unsigned.

entity ALUM is
    Port (
        A       : in  std_logic_vector(31 downto 0);
        B       : in  std_logic_vector(31 downto 0);
        selALUOp: in  std_logic_vector(2 downto 0);
        ALUOUT  : out std_logic_vector(31 downto 0);
        branch  : out std_logic_vector(2 downto 0) -- Assuming branch signals might be flags or similar
    );
end ALUM;

architecture Behavioral of ALUM is
begin
    process(selALUOp, A, B)
    begin
        case selALUOp is
            when "000" => -- Example operation (Addition)
                ALUOUT <= std_logic_vector(unsigned(A) + unsigned(B));
            when "001" => -- Example operation (Subtraction)
                ALUOUT <= std_logic_vector(unsigned(A) - unsigned(B));
            when "010" => -- Example operation (AND)
                ALUOUT <= A and B;
            when "011" => -- Example operation (OR)
                ALUOUT <= A or B;
            when "100" => -- Example operation (XOR)
                ALUOUT <= A xor B;
            when "101" => -- Shift left logical
                ALUOUT <= std_logic_vector(shift_left(unsigned(A), to_integer(unsigned(B(4 downto 0)))));
            when "110" => -- Shift right logical
                ALUOUT <= std_logic_vector(shift_right(unsigned(A), to_integer(unsigned(B(4 downto 0)))));
            when "111" => -- NOT operation
                ALUOUT <= not A;
            when others => -- Default case
                ALUOUT <= (others => '0'); -- Output zero on undefined operations
        end case;
    end process;

    -- Example for branch output: may need to be revised based on actual usage
    branch <= (others => '0'); -- Setting to 0 as default; customize as needed
end Behavioral;

