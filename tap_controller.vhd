library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;  -- This library provides to_integer and unsigned conversions

entity tap_controller is
    Port (
        tck  : in  std_logic;  -- Test clock
        tms  : in  std_logic;  -- Test mode select
        trst : in  std_logic;  -- Test reset (optional)
        tap_state : out std_logic_vector(3 downto 0); -- Output current TAP state
        tdi : in std_logic;    -- Input from TDI
        tdo : out std_logic := '0'    -- Output to TDO
    );
end tap_controller;

architecture Behavioral of tap_controller is

    -- Define state types for the FSM
    type state_type is (
        test_logic_reset, run_test_idle, select_dr_scan,
        capture_dr, shift_dr, exit1_dr, pause_dr,
        exit2_dr, update_dr, select_ir_scan,
        capture_ir, shift_ir, exit1_ir, pause_ir,
        exit2_ir, update_ir
    );
    
    signal state, next_state : state_type;
    signal count : integer := 0;
    signal curr_local_dr_reg : std_logic_vector(31 downto 0) := x"C0FFEE00";  -- Initialize with some value
    signal next_local_dr_reg : std_logic_vector(31 downto 0);  -- Initialize to zero

begin

    -- FSM process for state transitions based on TCK and TMS
    process(tck, trst) 
    begin
        if trst = '0' then
            state <= test_logic_reset;  -- Reset TAP to Test-Logic-Reset state
        elsif rising_edge(tck) then
            state <= next_state;  -- Transition to next state on TCK rising edge
        end if;
    end process;

    -- FSM next state logic based on the current state and TMS
    process(state, tms, count)  
    begin 
        case state is 
            -- Test-Logic-Reset state
            when test_logic_reset =>
                if tms = '1' then
                    next_state <= test_logic_reset;
                else
                    next_state <= run_test_idle;
                end if;

            -- Run-Test/Idle state
            when run_test_idle =>
                if tms = '1' then
                    next_state <= select_dr_scan;
                else
                    next_state <= run_test_idle;
                end if;

            -- Select-DR-Scan state
            when select_dr_scan =>
                if tms = '1' then
                    next_state <= select_ir_scan;
                else
                    next_state <= capture_dr;
                end if;

            -- Capture-DR state
            when capture_dr =>
                if tms = '1' then 
                    next_state <= exit1_dr;
                else
                    next_state <= shift_dr;
                end if;

            -- Shift-DR state 
            when shift_dr =>
                if count < 32 then  
                    -- Convert count to integer to use as an index
                    tdo <= curr_local_dr_reg(31-count);  -- Shift out the current bit
                     next_local_dr_reg(31-count) <= tdi;  -- Shift in the bit from TDI
              else 
          tdo <= curr_local_dr_reg(31);
          next_local_dr_reg(31) <= tdi; 
          end if;

                if tms = '1' then
                    next_state <= exit1_dr;
                else
                    next_state <= shift_dr;
                end if;

            -- Exit1-DR state
            when exit1_dr =>
                if tms = '1' then
                    next_state <= update_dr;
                else
                    next_state <= pause_dr;
                end if;

            -- Pause-DR state
            when pause_dr =>
                if tms = '1' then
                    next_state <= exit2_dr;
                else
                    next_state <= pause_dr; 
                end if;

            -- Exit2-DR state
            when exit2_dr =>
                if tms = '1' then
                    next_state <= update_dr;
                else
                    next_state <= shift_dr;
                end if;

            -- Update-DR state
            when update_dr => 
                -- Update curr_local_dr_reg with the newly shifted-in value from next_local_dr_reg
                curr_local_dr_reg <= next_local_dr_reg;
                -- Move to the next state
                if tms = '1' then
                    next_state <= select_dr_scan;
                else
                    next_state <= run_test_idle;
                end if;

            -- IR states (for completeness)
            when select_ir_scan =>
                if tms = '1' then
                    next_state <= test_logic_reset;
                else
                    next_state <= capture_ir;
                end if;
                

          

-- Capture-IR state
when capture_ir =>
    if tms = '1' then
        next_state <= exit1_ir;
    else
        next_state <= shift_ir;
    end if;

-- Shift-IR state
when shift_ir =>
    if tms = '1' then
        next_state <= exit1_ir;
    else
        next_state <= shift_ir;
    end if;

-- Exit1-IR state
when exit1_ir =>
    if tms = '1' then
        next_state <= update_ir;
    else
        next_state <= pause_ir;
    end if;

-- Pause-IR state
when pause_ir =>
    if tms = '1' then
        next_state <= exit2_ir;
    else
        next_state <= pause_ir;
    end if;

-- Exit2-IR state
when exit2_ir =>
    if tms = '1' then
        next_state <= update_ir;
    else
        next_state <= shift_ir;
    end if;

-- Update-IR state
when update_ir =>
    if tms = '1' then
        next_state <= select_dr_scan;
    else
        next_state <= run_test_idle;
    end if;

            
            when others =>
                next_state <= test_logic_reset;
        end case;
    end process;

    -- Output current state as a 4-bit vector
    process(state)
    begin
        case state is
            when test_logic_reset => tap_state <= "0000";
            when run_test_idle    => tap_state <= "0001";
            when select_dr_scan   => tap_state <= "0010";
            when capture_dr       => tap_state <= "0011";
            when shift_dr         => tap_state <= "0100";
            when exit1_dr         => tap_state <= "0101";
            when pause_dr         => tap_state <= "0110";
            when exit2_dr         => tap_state <= "0111";
            when update_dr        => tap_state <= "1000";
            when select_ir_scan   => tap_state <= "1001";
            when capture_ir       => tap_state <= "1010";
            when shift_ir         => tap_state <= "1011";
            when exit1_ir         => tap_state <= "1100";
            when pause_ir         => tap_state <= "1101";
            when exit2_ir         => tap_state <= "1110";
            when update_ir        => tap_state <= "1111";
            when others           => tap_state <= "0000";
        end case;
    end process;

    -- Clocked process to handle the count logic during shifting
    process(tck, trst)
    begin
        if trst = '0' then
            count <= 0;  -- Reset count to 0 when trst is asserted (active-low)
        elsif rising_edge(tck) then
            if state = shift_dr then  -- Check if in the SHIFT_DR state
                
                    count <= count + 1;  -- Increment the counter
else 
count <= 0;
end if;
        end if;
    end process;

end Behavioral;
