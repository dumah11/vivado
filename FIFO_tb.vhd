library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FIFO_tb is
end FIFO_tb;

architecture Behavioral of FIFO_tb is
    constant DATA_WIDTH : integer := 32;
    constant DEPTH      : integer := 512;

    signal clk        : std_logic := '0';
    signal reset      : std_logic := '0';
    signal write_en   : std_logic := '0';
    signal read_en    : std_logic := '0';
    signal write_data : std_logic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
    signal read_data  : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal full       : std_logic;
    signal empty      : std_logic;

    component FIFO_model
        generic (
            DATA_WIDTH : integer := 8;
            DEPTH      : integer := 512
        );
        port (
            clk        : in  std_logic;
            reset      : in  std_logic;
            write_en   : in  std_logic;
            read_en    : in  std_logic;
            write_data : in  std_logic_vector(DATA_WIDTH-1 downto 0);
            read_data  : out std_logic_vector(DATA_WIDTH-1 downto 0);
            full       : out std_logic;
            empty      : out std_logic
        );
    end component;

begin

    uut: FIFO_model
        generic map (
            DATA_WIDTH => DATA_WIDTH,
            DEPTH => DEPTH
        )
        port map (
            clk => clk,
            reset => reset,
            write_en => write_en,
            read_en => read_en,
            write_data => write_data,
            read_data => read_data,
            full => full,
            empty => empty
        );

    clk_process: process
    begin
        while true loop
            clk <= '0';
            wait for 5 ns;
            clk <= '1';
            wait for 5 ns;
        end loop;
    end process;

       stim_proc: process
    begin
        -- Reset the FIFO
        reset <= '1';
        wait for 20 ns;
        reset <= '0';
        wait for 10 ns;

        -- Write data into the FIFO
        for i in 0 to DEPTH-1 loop
            write_en <= '1';
            write_data <= std_logic_vector(to_unsigned(i, DATA_WIDTH));
            wait for 10 ns;
        end loop;
        write_en <= '0';

        -- Read data from the FIFO
        for i in 0 to DEPTH-1 loop
            read_en <= '1';
            wait for 10 ns;
        end loop;
        read_en <= '0';

        -- Simulate simultaneous read and write
        for i in 0 to DEPTH-1 loop
            write_en <= '1';
            read_en <= '1';
            write_data <= std_logic_vector(to_unsigned(i + DEPTH, DATA_WIDTH));
            wait for 10 ns;
        end loop;

        -- Stop read and write
        write_en <= '0';
        read_en <= '0';

        wait;
    end process;



end Behavioral;
