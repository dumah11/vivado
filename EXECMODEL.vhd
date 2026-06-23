library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Entity definition
entity EXECMODEL is
    port(
        rs1D   : in std_logic_vector(31 downto 0);
        rs2D   : in std_logic_vector(31 downto 0);
        extImm : in std_logic_vector(31 downto 0);
        selA   : in std_logic;  -- Single-bit selector
        selB   : in std_logic;  -- Single-bit selector
        PC     : in std_logic_vector(31 downto 0);
        A      : out std_logic_vector(31 downto 0);
        B      : out std_logic_vector(31 downto 0)
    );
end entity EXECMODEL;

-- Architecture definition
architecture behaviour of EXECMODEL is
begin
    process(selA, selB, rs1D, rs2D, extImm, PC)  -- Sensitivity list
    begin
        -- Determine output B based on selB
        case selB is
            when '0' =>
                B <= extImm;  -- Selects immediate value
            when '1' =>
                B <= rs2D;    -- Selects rs2D
            when others =>
                B <= (others => 'X');  -- Undefined state
        end case;

        -- Determine output A based on selA
        case selA is
            when '0' =>
                A <= PC;    -- Selects program counter
            when '1' =>
                A <= rs1D;  -- Selects rs1D
            when others =>
                A <= (others => 'X');  -- Undefined state
        end case;
    end process;
end architecture;
