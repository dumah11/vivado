library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Entity declaration for the testbench
entity EXECMODEL_tb is
    -- Testbench has no ports
end EXECMODEL_tb;

-- Architecture of the testbench
architecture behavior of EXECMODEL_tb is
    -- Component declaration of the EXECMODEL entity
    component EXECMODEL
        port(
            rs1D   : in std_logic_vector(31 downto 0);
            rs2D   : in std_logic_vector(31 downto 0);
            extImm : in std_logic_vector(31 downto 0);
            selA   : in std_logic;  -- single bit
            selB   : in std_logic;  -- single bit
            PC     : in std_logic_vector(31 downto 0);
            A      : out std_logic_vector(31 downto 0);
            B      : out std_logic_vector(31 downto 0)
        );
    end component;

    -- Signal declarations
    signal rs1D   : std_logic_vector(31 downto 0);
    signal rs2D   : std_logic_vector(31 downto 0);
    signal extImm : std_logic_vector(31 downto 0);
    signal selA   : std_logic; -- single bit
    signal selB   : std_logic; -- single bit
    signal PC     : std_logic_vector(31 downto 0);
    signal A      : std_logic_vector(31 downto 0);
    signal B      : std_logic_vector(31 downto 0);

    -- Instantiate the Unit Under Test (UUT)
    uut: EXECMODEL port map (
        rs1D   => rs1D,
        rs2D   => rs2D,
        extImm => extImm,
        selA   => selA,
        selB   => selB,
        PC     => PC,
        A      => A,
        B      => B
    );

begin
    -- Test process
    test_process: process
    begin
        -- Initialize Inputs
        rs1D <= (others => '0');
        rs2D <= (others => '0');
        extImm <= x"0000000A";  -- Example immediate value
        PC <= x"0000000B";  -- Example program counter value
        selA <= '0';
        selB <= '0';
        wait for 100 ns;

        -- Simple test case
        selA <= '1';
        selB <= '1';
        wait for 100 ns;

        -- Complete the simulation
        wait;
    end process;
end architecture;
