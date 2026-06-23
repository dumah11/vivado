library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tap_controller_tb is
    -- No ports in a testbench
end entity tap_controller_tb;

architecture tb of tap_controller_tb is

    -- Component declaration for the TAP controller to be tested
    component tap_controller
        port(
            tck       : in  std_logic;
            tms       : in  std_logic;
            trst      : in  std_logic;
            tap_state : out std_logic_vector(3 downto 0);
            tdi       : in  std_logic;
            tdo       : out std_logic
        );
    end component;

    -- Test signals
    signal tck       : std_logic := '0';
    signal tms       : std_logic := '0';
    signal trst      : std_logic := '0';
    signal tdi       : std_logic := '0';
    signal tdo       : std_logic := '0';
    signal tap_state : std_logic_vector(3 downto 0);

    -- Constant for clock period
    constant clk_period : time := 20 ns;

    -- Constant DEADBEEF for shifting
    constant DEADBEEF : std_logic_vector(31 downto 0) := "11011110101011011011111011101111";

begin

    -- Instantiate the TAP controller under test (UUT)
    uut: tap_controller
        port map (
            tck       => tck,
            tms       => tms,
            trst      => trst,
            tap_state => tap_state,
            tdi       => tdi,
            tdo       => tdo
        );

    -- Clock generation process
    clk_process : process
    begin
        tck <= '0';
        wait for clk_period / 2;
        tck <= '1';
        wait for clk_period / 2;
    end process;

    -- Stimulus process
    stim_proc: process
    begin
        -- Test case 1: Reset the TAP controller and observe initial behavior
        trst <= '0';  -- Activate reset
        wait for clk_period * 10;  -- Hold reset for 10 clock cycles
        trst <= '1';  -- Deactivate reset
        wait for clk_period * 5;   -- Give time for FSM to start

        -- Move to Select-DR-Scan
        tms <= '1';  -- Move to Select-DR-Scan
        wait for clk_period;
        
        -- Move to Capture-DR
        tms <= '0';  -- Move to Capture-DR
        wait for clk_period;

        -- Shift DEADBEEF bit by bit in Shift-DR state
        for i in 0 to 31 loop
            tdi <= DEADBEEF(i);  -- Shift in DEADBEEF bit by bit
            wait for clk_period;  -- Wait for each clock cycle
        end loop;

        -- Move to Exit1-DR
        tms <= '1';  -- Move to Exit1-DR
        wait for clk_period;

        -- Move to Update-DR
        tms <= '1';  -- Move to Update-DR
        wait for clk_period;

        -- Move back to Run-Test/Idle
        tms <= '0';  -- Go back to Run-Test/Idle
        wait for clk_period * 10;  -- Wait in idle state for 10 cycles

        -- Second round: Go back to Select-DR-Scan, Capture-DR, and Shift-DR
        -- Move to Select-DR-Scan
        tms <= '1';  -- Move to Select-DR-Scan
        wait for clk_period;

        -- Move to Capture-DR
        tms <= '0';  -- Move to Capture-DR
        wait for clk_period;

        -- Shift DEADBEEF again bit by bit in Shift-DR state
        for i in 0 to 31 loop
            tdi <= DEADBEEF(31-i);  -- Shift in DEADBEEF bit by bit again
            wait for clk_period;  -- Wait for each clock cycle
        end loop; 

        -- Move to Exit1-DR
        tms <= '1';  -- Move to Exit1-DR
        wait for clk_period;

        -- Move to Update-DR again
        tms <= '1';  -- Move to Update-DR
        wait for clk_period;

        -- Move back to Run-Test/Idle again
        tms <= '0';  -- Go back to Run-Test/Idle
        wait for clk_period * 10;  -- Wait in idle state for 10 cycles

        -- Stop the simulation
        wait;
    end process;

end architecture tb;
