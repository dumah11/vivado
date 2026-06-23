library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity fsm_filetb is
    -- No ports in a testbench
end entity fsm_filetb;

architecture tb of fsm_filetb is

    -- Component declaration for the FSM to be tested (without alive and c_count)
    component fsm_file2
        port(
            A     : in  std_logic;
            clk   : in  std_logic;
            rst   : in  std_logic
        );
    end component;

    -- Test signals
    signal A     : std_logic := '0';
    signal clk   : std_logic := '0';
    signal rst   : std_logic := '0';

    -- Clock period constant
    constant clk_period : time := 10 ns;

begin

    -- Instantiate the FSM under test (UUT)
    uut: fsm_file2
        port map (
            A => A,
            clk => clk,
            rst => rst
        );

    -- Clock generation process
    clk_process : process
    begin
        clk <= '0';
        wait for clk_period / 2;
        clk <= '1';
        wait for clk_period / 2;
    end process;

    -- Stimulus process
    stim_proc: process
    begin
        -- Test case 1: Reset the FSM and observe initial behavior
        rst <= '0';  -- Activate reset
        A <= '0';    -- A stays low initially
        wait for clk_period * 2;

        -- De-assert reset, FSM should move to CONFIG
        rst <= '1';  -- Deactivate reset
        wait for clk_period * 2;

        -- Test case 2: Set A to '1', FSM should count and transition to DRIVE
        A <= '1';  -- Set A to 1 to trigger counting in CONFIG state
        wait for clk_period * 5;  -- Let the counter increment

        -- Test case 3: Reset FSM during DRIVE state
        A <= '0';  -- A goes back to 0
        rst <= '0';  -- Activate reset while in DRIVE
        wait for clk_period * 2;

        -- De-assert reset again
        rst <= '1';
        wait for clk_period * 3;

        -- Test case 4: A transitions between 1 and 0 to verify behavior
        A <= '1';  -- A goes high again
        wait for clk_period * 2;
        A <= '0';  -- A goes low
        wait for clk_period * 2;

        -- Stop the simulation
        wait;
    end process;

end architecture tb;


