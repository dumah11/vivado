-- SPI with AHB-Lite interface (with internal address decoding and burst/size handling)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity SPI_M is
    generic (
        DATA_WIDTH : integer := 8;      -- SPI data width (typically 8 bits)
        CLOCK_FREQ : integer := 50000000 -- System clock frequency (e.g., 50 MHz)
    );
    port (
        -- AHB-Lite Interface signals
        SPI_HCLK    : in  std_logic;  -- AHB clock
        SPI_HRESETn : in  std_logic;  -- AHB reset (active low)
        SPI_HADDR   : in  std_logic_vector(31 downto 0); -- AHB address bus
        SPI_HTRANS  : in  std_logic_vector(1 downto 0); -- AHB transfer type
        SPI_HWRITE  : in  std_logic;  -- AHB write enable
        SPI_HWDATA  : in  std_logic_vector(31 downto 0); -- AHB write data bus
        SPI_HRDATA  : out std_logic_vector(31 downto 0); -- AHB read data bus
        SPI_HREADY  : out std_logic;  -- AHB ready signal
        SPI_HRESP   : out std_logic;  -- AHB response signal
        SPI_HBURST  : in  std_logic_vector(2 downto 0); -- AHB burst type
        SPI_HSIZE   : in  std_logic_vector(2 downto 0); -- AHB transfer size

        -- SPI Interface signals
        SPI_CLK   : out std_logic;  -- SPI clock
        SPI_MOSI  : out std_logic;  -- SPI Master Out Slave In
        SPI_MISO  : in  std_logic;  -- SPI Master In Slave Out
        SPI_CS    : out std_logic   -- SPI Chip Select
    );
end SPI_M;

architecture Behavioral of SPI_M is
    -- Internal registers for data storage
    signal spi_data_reg : std_logic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
    signal spi_read_data : std_logic_vector(31 downto 0) := (others => '0');
    signal spi_ready : std_logic := '1'; -- AHB ready signal
    signal spi_response : std_logic := '0'; -- AHB response signal

    -- Address range for SPI
    constant SPI_BASE_ADDR : std_logic_vector(31 downto 0) := x"4000_0000"; -- Example base address for SPI

    -- SPI control signals
    signal spi_clk_reg : std_logic := '0';
    signal spi_mosi_reg : std_logic := '0';
    signal spi_cs_reg : std_logic := '1';  -- SPI Chip Select, active low

    -- Burst and size handling
    signal burst_count : integer := 0;
    signal data_count : integer := 0;

begin
    -- AHB Interface process for handling transfers
    process (SPI_HCLK, SPI_HRESETn)
    begin
        if SPI_HRESETn = '0' then
            -- Reset all signals
            spi_ready <= '1';
            spi_response <= '0';
            spi_read_data <= (others => '0');
            spi_data_reg <= (others => '0');
            spi_cs_reg <= '1';  -- Deactivate SPI
        elsif rising_edge(SPI_HCLK) then
            -- Check if the address matches the SPI address range
            if SPI_HADDR(31 downto 12) = SPI_BASE_ADDR then
                -- SPI selected
                spi_ready <= '0'; -- AHB access in progress

                -- Handle HSIZE (data size)
                case SPI_HSIZE is
                    when "000" =>  -- Byte transfer
                        data_count <= 1;
                    when "001" =>  -- Halfword transfer
                        data_count <= 2;
                    when "010" =>  -- Word transfer
                        data_count <= 4;
                    when others =>
                        data_count <= 1; -- Default to byte
                end case;

                -- Handle HBURST (burst transfer)
                if SPI_HBURST = "000" then
                    burst_count <= 1;  -- Single transfer
                elsif SPI_HBURST = "001" then
                    burst_count <= burst_count + 1;  -- Incrementing burst
                elsif SPI_HBURST = "011" then
                    burst_count <= burst_count + 1;  -- Wrapping burst
                else
                    burst_count <= 1;  -- Default to single transfer
                end if;

                -- Perform read/write based on HWRITE
                if SPI_HADDR(3 downto 0) = "0000" then
                    if SPI_HWRITE = '1' then
                        -- Write to SPI data register
                        spi_data_reg <= SPI_HWDATA(DATA_WIDTH-1 downto 0);
                    else
                        -- Read from SPI data register
                        spi_read_data(DATA_WIDTH-1 downto 0) <= spi_data_reg;
                    end if;
                end if;

                -- Signal the transaction is complete
                spi_ready <= '1';  -- Ready for next transaction
            else
                -- If the address doesn't match the SPI range, remain ready but idle
                spi_ready <= '1';
            end if;
        end if;
    end process;

    -- SPI Transfer Process
    process (SPI_HCLK, SPI_HRESETn)
    begin
        if SPI_HRESETn = '0' then
            spi_clk_reg <= '0';
            spi_mosi_reg <= '0';
            spi_cs_reg <= '1';  -- Deactivate SPI
        elsif rising_edge(SPI_HCLK) then
            -- SPI clock toggling for data transfer
            spi_clk_reg <= not spi_clk_reg;
            if spi_clk_reg = '1' then
                -- Output data on MOSI
                spi_mosi_reg <= spi_data_reg(DATA_WIDTH-1);
            end if;
        end if;
    end process;

    -- SPI Output
    SPI_CLK <= spi_clk_reg;
    SPI_MOSI <= spi_mosi_reg;
    SPI_CS <= spi_cs_reg;
    SPI_HRDATA <= spi_read_data;
    SPI_HREADY <= spi_ready;
    SPI_HRESP <= spi_response;

end Behavioral;
 