-- SSI with AHB-Lite interface (with internal address decoding and burst/size handling)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity SSI_Model is
    generic (
        DATA_WIDTH : integer := 8;      -- SSI data width (typically 8 bits)
        CLOCK_FREQ : integer := 50000000 -- System clock frequency (e.g., 50 MHz)
    );
    port (
        -- AHB-Lite Interface signals
        SSI_HCLK    : in  std_logic;  -- AHB clock
        SSI_HRESETn : in  std_logic;  -- AHB reset (active low)
        SSI_HSEL    : in  std_logic;  -- AHB select signal
        SSI_HADDR   : in  std_logic_vector(31 downto 0); -- AHB address bus
        SSI_HTRANS  : in  std_logic_vector(1 downto 0); -- AHB transfer type
        SSI_HWRITE  : in  std_logic;  -- AHB write enable
        SSI_HWDATA  : in  std_logic_vector(31 downto 0); -- AHB write data bus
        SSI_HRDATA  : out std_logic_vector(31 downto 0); -- AHB read data bus
        SSI_HREADY  : out std_logic;  -- AHB ready signal
        SSI_HRESP   : out std_logic;  -- AHB response signal
        SSI_HBURST  : in  std_logic_vector(2 downto 0); -- AHB burst type
        SSI_HSIZE   : in  std_logic_vector(2 downto 0); -- AHB transfer size

        -- SSI Interface signals
        SSI_CLK   : in  std_logic;  -- SSI clock
        SSI_DATA  : inout std_logic;  -- SSI data line
        SSI_SS    : in  std_logic   -- SSI slave select (active low)
    );
end SSI_Model;

architecture Behavioral of SSI_Model is
    -- Internal registers for data storage
    signal ssi_data_reg : std_logic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
    signal ssi_ahb_read_data : std_logic_vector(31 downto 0) := (others => '0');
    signal ssi_ahb_ready : std_logic := '1';
    signal ssi_ahb_response : std_logic := '0';

    -- SSI control signals
    signal ssi_bit_count : integer range 0 to DATA_WIDTH-1 := 0;
    signal ssi_data_in_progress : std_logic := '0';
    signal ssi_data_out : std_logic := '0';
    signal ssi_shift_reg : std_logic_vector(DATA_WIDTH-1 downto 0) := (others => '0');

    -- Burst and size handling
    signal ssi_burst_count : integer := 0;
    signal ssi_data_count : integer := 0;

    -- Address range for SSI
    constant SSI_BASE_ADDR : std_logic_vector(31 downto 0) := x"4006_0000"; -- Example base address for SSI

begin 
    -- AHB Interface process for handling transfers
    process (SSI_HCLK, SSI_HRESETn)
    begin
        if SSI_HRESETn = '0' then
            -- Reset all signals
            ssi_ahb_ready <= '1';
            ssi_ahb_response <= '0';
            ssi_ahb_read_data <= (others => '0');
            ssi_data_reg <= (others => '0');
            ssi_data_in_progress <= '0';
        elsif rising_edge(SSI_HCLK) then
            if SSI_HSEL = '1' and SSI_HTRANS(1) = '1' then
                ssi_ahb_ready <= '0'; -- AHB access in progress

                -- Handle HSIZE (data size)
                case SSI_HSIZE is
                    when "000" =>  -- Byte transfer
                        ssi_data_count <= 1;
                    when "001" =>  -- Halfword transfer
                        ssi_data_count <= 2;
                    when "010" =>  -- Word transfer
                        ssi_data_count <= 4;
                    when others =>
                        ssi_data_count <= 1; -- Default to byte
                end case;

                -- Handle HBURST (burst transfer)
                if SSI_HBURST = "000" then
                    ssi_burst_count <= 1;  -- Single transfer
                elsif SSI_HBURST = "001" then
                    ssi_burst_count <= ssi_burst_count + 1;  -- Incrementing burst
                elsif SSI_HBURST = "011" then
                    ssi_burst_count <= ssi_burst_count + 1;  -- Wrapping burst
                else
                    ssi_burst_count <= 1;  -- Default to single transfer
                end if;

                -- Check if the address matches the SSI address range
                if SSI_HADDR(31 downto 12) = SSI_BASE_ADDR then
                    -- SSI selected
                    if SSI_HWRITE = '1' then
                        -- Write to SSI data register
                        ssi_data_reg <= SSI_HWDATA(DATA_WIDTH-1 downto 0);
                    else
                        -- Read from SSI data register
                        ssi_ahb_read_data(DATA_WIDTH-1 downto 0) <= ssi_data_reg;
                    end if;
                end if;

                -- Signal the transaction is complete
                ssi_ahb_ready <= '1';
            else
                ssi_ahb_ready <= '1';
            end if;
        end if;
    end process;

    -- SSI Communication Process
    process (SSI_CLK, SSI_HRESETn)
    begin
        if SSI_HRESETn = '0' then
            ssi_bit_count <= 0;
            ssi_data_in_progress <= '0';
            ssi_shift_reg <= (others => '0');
        elsif rising_edge(SSI_CLK) then
            if SSI_SS = '0' then
                -- Start receiving or sending data when slave select is active (low)
                ssi_data_in_progress <= '1';
                -- Shift in data from the SSI_DATA line
                ssi_shift_reg <= ssi_shift_reg(DATA_WIDTH-2 downto 0) & SSI_DATA;
                ssi_bit_count <= ssi_bit_count + 1;

                if ssi_bit_count = DATA_WIDTH-1 then
                    ssi_bit_count <= 0;
                    ssi_data_in_progress <= '0';
                    ssi_data_reg <= ssi_shift_reg; -- Update the data register with received data
                end if;
            else
                -- Deactivate the data transfer when SSI_SS is high
                ssi_data_in_progress <= '0';
                ssi_bit_count <= 0;
            end if;
        end if;
    end process;

    -- Output signals
    SSI_HRDATA <= ssi_ahb_read_data;
    SSI_HREADY <= ssi_ahb_ready;
    SSI_HRESP <= ssi_ahb_response;
    SSI_DATA <= ssi_data_out when SSI_SS = '0' else 'Z'; -- Tri-state the output when not selected

end Behavioral;
