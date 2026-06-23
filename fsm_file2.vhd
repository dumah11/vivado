library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity fsm_file2 is
    port ( 
        A    : in std_logic;
        rst  : in std_logic;
        clk  : in std_logic
    );
end entity fsm_file2;

architecture Behavioral of fsm_file2 is 
    signal c_count    : std_logic_vector(1 downto 0);  -- 2-bit counter
    signal alive      : std_logic;
    
    type State_type is (IDLE, CONFIG, DRIVE);
    signal next_state : State_type := IDLE;
    signal state      : State_type := IDLE;

begin

-- Process 1: State Register (Clocked Process)
process(clk, rst)
begin
    if rst = '0' then
        state <= IDLE;  -- Reset to IDLE when reset is active
    elsif rising_edge(clk) then
        state <= next_state;  -- Update state on clock edge
    end if;
end process;

-- Process 2: State Transition Logic (Combinational)
process(rst, state, A)
begin
    if rst = '0' then
        next_state <= IDLE;  -- Reset next state to IDLE
    else
        case state is
            when IDLE =>
                alive <= '0';
                if A = '1' then
                    next_state <= CONFIG;  -- Transition to CONFIG
                end if;
            
            when CONFIG =>
               if A = '1' then
                        if unsigned(c_count) < 3 then
                            c_count <= std_logic_vector(unsigned(c_count) + 1);  -- Increment counter
                        else
                            state <= DRIVE;  -- Move to DRIVE when count reaches 3
                        end if;
                    end if;
                    if A = '0' then
                        c_count <= "00";  -- Reset counter when A goes low
                    end if;
                    if rst = '0' then
                        state <= IDLE;  -- Reset state when rst goes low
                    end if;

            when DRIVE =>
                alive <= '1';
                if rst = '0' then
                    next_state <= IDLE;  -- Reset to IDLE on rst
                end if;
                
            when others =>
                next_state <= IDLE;  -- Default state
                alive <= '0';
        end case;
    end if;
end process;

-- Process 3: Counter Logic (Clocked Process)
process(clk, rst, A)
begin 
    if rst = '0' then
        c_count <= "00";  -- Reset counter on rst
    elsif rising_edge(clk) then
        if state = CONFIG then 
            if A = '1' then
                if unsigned(c_count) < 3 then
                    c_count <= std_logic_vector(unsigned(c_count) + 1);  -- Increment counter
                    end if;
                    if A = '0' then 
                    
                   
                c_count <= "00";  -- Reset counter when A = 0
                end if;
            end if;
        end if;
    end if;
end process;

end Behavioral;
