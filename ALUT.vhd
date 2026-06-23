library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALUT is
-- Testbench has no ports
end ALUT;

architecture test of ALUT is
    -- Component Declaration for the ALU
    component ALUM
        Port (
            A       : in  std_logic_vector(31 downto 0);
            B       : in  std_logic_vector(31 downto 0);
            selALUOp: in  std_logic_vector(2 downto 0);
            ALUOUT  : out std_logic_vector(31 downto 0);
            branch  : out std_logic_vector(2 downto 0)
        );
    end component;

    -- Signals for interfacing with the ALU component
    signal A       : std_logic_vector(31 downto 0);
    signal B       : std_logic_vector(31 downto 0);
    signal selALUOp: std_logic_vector(2 downto 0);
    signal ALUOUT  : std_logic_vector(31 downto 0);
    signal branch  : std_logic_vector(2 downto 0);

begin
    -- Instantiate the ALU
    uut: ALUM port map (
        A       => A,
        B       => B,
        selALUOp=> selALUOp,
        ALUOUT  => ALUOUT,
        branch  => branch
    );

    -- Test Process
    test_proc: process
    begin
        -- Test case 1: Addition
        A       <= std_logic_vector(to_unsigned(15, 32));
        B       <= std_logic_vector(to_unsigned(10, 32));
        selALUOp<= "000";  -- Addition operation
        wait for 10 ns;
        
        -- Test case 2: Subtraction
        A       <= std_logic_vector(to_unsigned(20, 32));
        B       <= std_logic_vector(to_unsigned(5, 32));
        selALUOp<= "001";  -- Subtraction operation
        wait for 10 ns;
        
        -- Test case 3: AND
        A       <= std_logic_vector(to_unsigned(12, 32)); -- Binary: 1100
        B       <= std_logic_vector(to_unsigned(9, 32));  -- Binary: 1001
        selALUOp<= "010";  -- AND operation
        wait for 10 ns;
        
        -- Test case 4: OR
        A       <= std_logic_vector(to_unsigned(12, 32)); -- Binary: 1100
        B       <= std_logic_vector(to_unsigned(9, 32));  -- Binary: 1001
        selALUOp<= "011";  -- OR operation
        wait for 10 ns;
        
        -- Finish testing
        wait;
    end process;

end test;

