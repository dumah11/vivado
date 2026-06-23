library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity I2CM is
    Port (
        clk        : in std_logic;              -- System clock
        reset_n    : in std_logic;              -- Active low reset
        ena        : in std_logic;              -- Enable signal for I2C operations
        rw         : in std_logic;              -- Read/Write control signal (1 for read, 0 for write)
        addr       : in std_logic_vector(31 downto 0); -- Address for operations
        data_wr    : in std_logic_vector(7 downto 0);  -- Data to write
        data_rd    : out std_logic_vector(7 downto 0); -- Data read from slaves
        busy       : out std_logic;             -- Busy signal
        ack_error  : out std_logic;             -- Acknowledge error signal from slave
        scl        : out std_logic;             -- I2C clock line
        sda        : inout std_logic            -- I2C data line
    );
end I2CM;

architecture Behavioral of I2CM is
   constant CTRL_REG_ADDR : std_logic_vector(31 downto 0) := x"00030000";  -- Corrected to 32 bits
constant DATA_REG_ADDR : std_logic_vector(31 downto 0) := x"0001A2B3"; -- Memory-mapped register addresses
   -- Data register

    -- State machine states
    type state_type is (idle, start, write_byte, read_byte, stop, error);
    signal state : state_type := idle;

    -- Byte and bit counters
    signal bit_count : integer range 0 to 8 := 0;  -- 8 data bits + ACK bit

    -- Internal signals for data handling and control
    signal sda_internal : std_logic := '1';
    signal scl_internal : std_logic := '1';
    signal data_buffer : std_logic_vector(7 downto 0) := (others => '0');

begin
    -- I2C clock generation (simplified version)
    scl <= scl_internal;

    -- Bidirectional SDA line handling
    sda <= sda_internal when ena = '1' and state /= read_byte else 'Z';

    -- I2C master operation with memory-mapped registers
    process(clk, reset_n)
    begin
        if reset_n = '0' then
            state <= idle;
            scl_internal <= '1'; -- Ensure SCL is high when idle/reset
            sda_internal <= '1'; -- Ensure SDA is high when idle/reset
            busy <= '0';
            ack_error <= '0';
            data_rd <= (others => '0');
        elsif rising_edge(clk) then
            case state is
                when idle =>
                    if ena = '1' and addr = CTRL_REG_ADDR and data_wr(0) = '1' then
                        -- Start condition triggered by control register
                        sda_internal <= '0';
                        state <= start;
                        busy <= '1';
                    end if;

                when start =>
                    if rw = '0' then
                        state <= write_byte;
                    else
                        state <= read_byte;
                    end if;
                    scl_internal <= '0'; -- Start driving SCL for data transfer

                when write_byte =>
                    if bit_count < 8 then
                        sda_internal <= data_wr(bit_count);
                        bit_count <= bit_count + 1;
                    else
                        state <= stop;
                    end if;

                when read_byte =>
                    if bit_count < 8 then
                        data_buffer(bit_count) <= sda;
                        bit_count <= bit_count + 1;
                    else
                        state <= stop;
                    end if;
                    if addr = DATA_REG_ADDR then
                        data_rd <= data_buffer; -- Read data into register
                    end if;

                when stop =>
                    sda_internal <= '1'; -- Stop condition
                    state <= idle;
                    busy <= '0';

                when error =>
                    ack_error <= '1'; -- Handle ACK errors
                    state <= stop;

                when others =>
                    state <= idle;
            end case;
        end if;
    end process;
end Behavioral;
