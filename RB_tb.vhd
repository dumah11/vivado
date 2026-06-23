library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RB_tb is
end entity RB_tb;

architecture sim of RB_tb is
    -- Signals to connect to the DUT (Device Under Test)
    signal ce      : std_logic;
    signal rwr     : std_logic;
    signal rd      : std_logic_vector(4 downto 0);
    signal rs1     : std_logic_vector(4 downto 0);
    signal rs2     : std_logic_vector(4 downto 0);
    signal rs1D    : std_logic_vector(31 downto 0);
    signal rs2D    : std_logic_vector(31 downto 0);
    signal WBData  : std_logic_vector(31 downto 0);
    signal rst     : std_logic;
    signal clk     : std_logic := '0'; -- Initial clock state

    -- Clock period (100ns -> 10 MHz)
    constant clk_period : time := 100 ns;

begin
    -- Instantiate the Device Under Test (DUT)
    DUT: entity work.RBmodel
        port map(
            ce      => ce,
            rwr     => rwr,
            rd      => rd,
            rs1     => rs1,
            rs2     => rs2,
            rs1D    => rs1D,
            rs2D    => rs2D,
            WBData  => WBData,
            rst     => rst,
            clk     => clk
        );

    -- Clock generation
    clk_process : process
    begin
        while True loop
            clk <= '0';
            wait for clk_period / 2;
            clk <= '1';
            wait for clk_period / 2;
        end loop;
    end process;

    -- Stimulus process
    stimulus: process
    begin
        -- Test 1: Reset the system
        rst <= '1';
        ce <= '0';
        rwr <= '0';
        rd <= (others => '0');
        rs1 <= (others => '0');
        rs2 <= (others => '0');
        WBData <= (others => '0');
        wait for 200 ns;  -- Wait for reset to propagate

        -- Release reset
        rst <= '0';
        wait for clk_period * 2;  -- Allow a few clock cycles

        -- Test 2: Write data to register 1
        ce <= '1';
        rwr <= '1';
        rd <= "00001";  -- Writing to register 1
        WBData <= x"AAAAAAAA";  -- Data to write
        wait for clk_period * 2;

        -- Test 3: Read data from register 1 and register 2
        ce <= '1';
        rwr <= '0';  -- Disable writing, now we read
        rs1 <= "00001";  -- Reading from register 1
        rs2 <= "00001";  -- Register 2 (still empty)
        wait for clk_period * 2;

        -- Check rs1D and rs2D outputs in the simulator
        -- rs1D should be "AAAAAAAA", rs2D should be "00000000"

        -- Test 4: Write data to register 2
        rwr <= '1';  -- Enable writing again
        rd <= "00010";  -- Writing to register 2
        WBData <= x"55555555";  -- New data to write
        wait for clk_period * 2;

        -- Test 5: Read from register 2
        rwr <= '0';  -- Disable writing, read register 2
        rs1 <= "00010";  -- Reading from register 2
        rs2 <= "00010";  -- Reading from register 1
        wait for clk_period * 2;

        -- Check rs1D and rs2D outputs in the simulator
        -- rs1D should be "55555555", rs2D should be "AAAAAAAA"

        -- End the simulation
        wait;
    end process;
end architecture sim;
