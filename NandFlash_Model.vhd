library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
entity NANDFlash_Model is
    generic (
        DATA_WIDTH : integer := 8;       -- NAND data bus width (typically 8 bits)
        ADDR_WIDTH : integer := 24       -- NAND address width (typically 24 bits)
    ); 
    port (
        -- AHB-Lite Interface signals
        NAND_HCLK    : in  std_logic;  -- AHB clock
        NAND_HRESETn : in  std_logic;  -- AHB reset (active low)
        NAND_HSEL    : in  std_logic;  -- AHB select signal
        NAND_HADDR   : in  std_logic_vector(31 downto 0); -- AHB address bus
        NAND_HTRANS  : in  std_logic_vector(1 downto 0); -- AHB transfer type
        NAND_HWRITE  : in  std_logic;  -- AHB write enable
        NAND_HWDATA  : in  std_logic_vector(31 downto 0); -- AHB write data bus
        NAND_HRDATA  : out std_logic_vector(31 downto 0); -- AHB read data bus
        NAND_HREADY  : out std_logic;  -- AHB ready signal
        NAND_HRESP   : out std_logic;  -- AHB response signal
        NAND_HBURST  : in  std_logic_vector(2 downto 0); -- AHB burst type
        NAND_HSIZE   : in  std_logic_vector(2 downto 0); -- AHB transfer size

        -- NAND Flash Interface signals
        NAND_CLE  : out std_logic; -- Command Latch Enable
        NAND_ALE  : out std_logic; -- Address Latch Enable
        NAND_WE   : out std_logic; -- Write Enable
        NAND_RE   : out std_logic; -- Read Enable
        NAND_WP   : out std_logic; -- Write Protect
        NAND_RB   : in  std_logic; -- Ready/Busy
        NAND_IO   : inout std_logic_vector(DATA_WIDTH-1 downto 0) -- Data bus
    );
end NANDFlash_Model;

architecture Behavioral of NANDFlash_Model is
    -- Internal registers for data storage
    signal nand_data_reg : std_logic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
    signal nand_read_data : std_logic_vector(31 downto 0) := (others => '0');
    signal nand_ready : std_logic := '1';
    signal nand_response : std_logic := '0';

    -- NAND control signals
    signal nand_cle_reg : std_logic := '0';
    signal nand_ale_reg : std_logic := '0';
    signal nand_we_reg : std_logic := '1';  -- Active low, so start as inactive
    signal nand_re_reg : std_logic := '1';  -- Active low, so start as inactive
    signal nand_wp_reg : std_logic := '0';  -- Active low, enable write protect

    -- State machine for NAND operations
    type state_type is (IDLE, WRITE_COMMAND, WRITE_ADDRESS, WRITE_DATA, READ_DATA);
    signal current_state : state_type := IDLE;

    -- Internal signals for NAND operation
    signal nand_address : std_logic_vector(ADDR_WIDTH-1 downto 0) := (others => '0');
    signal data_out_enable : std_logic := '0';
    signal data_in_reg : std_logic_vector(DATA_WIDTH-1 downto 0) := (others => '0');

    -- Burst and size handling
    signal burst_count : integer := 0;
    signal data_count  : integer := 0;

    -- Address range for NAND Flash
    constant NAND_BASE_ADDR : std_logic_vector(31 downto 0) := x"4008_0000"; -- Example base address for NAND Flash

begin
    -- AHB Interface process for handling transfers
    process (NAND_HCLK, NAND_HRESETn)
    begin
        if NAND_HRESETn = '0' then
            -- Reset all signals
            nand_ready <= '1';
            nand_response <= '0';
            nand_read_data <= (others => '0');
            nand_data_reg <= (others => '0');
            current_state <= IDLE;
        elsif rising_edge(NAND_HCLK) then
            if NAND_HSEL = '1' and NAND_HTRANS(1) = '1' then
                nand_ready <= '0'; -- AHB access in progress

                -- Handle NAND_HSIZE (data size)
                case NAND_HSIZE is
                    when "000" =>  -- Byte transfer
                        data_count <= 1;
                    when "001" =>  -- Halfword transfer
                        data_count <= 2;
                    when "010" =>  -- Word transfer
                        data_count <= 4;
                    when others =>
                        data_count <= 1; -- Default to byte
                end case;

                -- Handle NAND_HBURST (burst transfer)
                if NAND_HBURST = "000" then
                    burst_count <= 1;  -- Single transfer
                elsif NAND_HBURST = "001" then
                    burst_count <= burst_count + 1;  -- Incrementing burst
                elsif NAND_HBURST = "011" then
                    burst_count <= burst_count + 1;  -- Wrapping burst
                else
                    burst_count <= 1;  -- Default to single transfer
                end if;

                -- Check if the address matches the NAND address range
                if NAND_HADDR(31 downto 12) = NAND_BASE_ADDR then
                    -- NAND selected
                    if NAND_HWRITE = '1' then
                        -- Writing data to NAND Flash
                        if NAND_HADDR(3) = '0' then
                            nand_cle_reg <= '1'; -- Command phase
                            nand_data_reg <= NAND_HWDATA(DATA_WIDTH-1 downto 0);
                            current_state <= WRITE_COMMAND;
                        elsif NAND_HADDR(3) = '1' then
                            nand_ale_reg <= '1'; -- Address phase
                            nand_address(ADDR_WIDTH-1 downto 0) <= NAND_HWDATA(ADDR_WIDTH-1 downto 0);
                            current_state <= WRITE_ADDRESS;
                        else
                            -- Data write phase
                            nand_data_reg <= NAND_HWDATA(DATA_WIDTH-1 downto 0);
                            current_state <= WRITE_DATA;
                        end if;
                    else
                        -- Reading data from NAND Flash
                        current_state <= READ_DATA;
                        nand_read_data(DATA_WIDTH-1 downto 0) <= nand_data_reg;
                    end if;
                end if;

                -- Signal the transaction is complete
                nand_ready <= '1';
            else
                nand_ready <= '1';
            end if;
        end if;
    end process;

    -- NAND Operation Process
    process (NAND_HCLK, NAND_HRESETn)
    begin
        if NAND_HRESETn = '0' then
            nand_cle_reg <= '0';
            nand_ale_reg <= '0';
            nand_we_reg <= '1';
            nand_re_reg <= '1';
            current_state <= IDLE;
        elsif rising_edge(NAND_HCLK) then
            case current_state is
                when IDLE =>
                    -- Do nothing, waiting for AHB transaction

                when WRITE_COMMAND =>
                    -- Send command to NAND
                    nand_we_reg <= '0';
                    nand_cle_reg <= '1';
                    data_out_enable <= '1';
                    current_state <= IDLE;
                    nand_we_reg <= '1';
                    nand_cle_reg <= '0';

                when WRITE_ADDRESS =>
                    -- Send address to NAND
                    nand_we_reg <= '0';
                    nand_ale_reg <= '1';
                    data_out_enable <= '1';
                    current_state <= IDLE;
                    nand_we_reg <= '1';
                    nand_ale_reg <= '0';

                when WRITE_DATA =>
                    -- Write data to NAND
                    nand_we_reg <= '0';
                    data_out_enable <= '1';
                    current_state <= IDLE;
                    nand_we_reg <= '1';

                when READ_DATA =>
                    -- Read data from NAND
                    nand_re_reg <= '0';
                    data_out_enable <= '0';
                    data_in_reg <= NAND_IO;
                    current_state <= IDLE;
                    nand_re_reg <= '1';

                when others =>
                    current_state <= IDLE;
            end case;
        end if;
    end process;

    -- Output Assignments
    NAND_HRDATA <= nand_read_data;
    NAND_HREADY <= nand_ready;
    NAND_HRESP <= nand_response;

    -- NAND Flash Control Signals
    NAND_CLE <= nand_cle_reg;
    NAND_ALE <= nand_ale_reg;
    NAND_WE <= nand_we_reg;
    NAND_RE <= nand_re_reg;
    NAND_WP <= nand_wp_reg;

    -- NAND Data Bus Tristate Control
    NAND_IO <= nand_data_reg when data_out_enable = '1' else (others => 'Z');
end Behavioral;
