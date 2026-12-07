library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity riscv_performance_counter is
    port (
        i_clk  : in std_logic;
        i_rstn : in std_logic;

        -- Remettre les compteurs a zero au prochain front montant
        i_clear : in std_logic;

        -- Compter seulement pendant la periode de mesure
        i_enable : in std_logic;

        -- Vaut 1 quand une instruction termine le pipeline (incluant store and branchements)
        -- Vaut 0 pour une bulle ou une instruction annulee
        i_retire_valid : in std_logic;

        -- Valeurs conservees lorsque i_enable = 0
        o_cycles       : out std_logic_vector(31 downto 0);
        o_instructions : out std_logic_vector(31 downto 0)
    );
end entity riscv_performance_counter;

architecture beh of riscv_performance_counter is

    signal cycle_count       : unsigned(31 downto 0);
    signal instruction_count : unsigned(31 downto 0);

begin

    process(i_clk, i_rstn)
    begin
        if i_rstn = '0' then
            cycle_count       <= (others => '0');
            instruction_count <= (others => '0');

        elsif rising_edge(i_clk) then

            -- Remise a 0 est prioritaire
            if i_clear = '1' then
                cycle_count       <= (others => '0');
                instruction_count <= (others => '0');

            elsif i_enable = '1' then

                -- Compter tous les cycles meme pendant un stall
                cycle_count <= cycle_count + 1;

                -- Compter seulement les instructions terminees
                if i_retire_valid = '1' then
                    instruction_count <= instruction_count + 1;
                end if;

            end if;
        end if;
    end process;

    o_cycles       <= std_logic_vector(cycle_count);
    o_instructions <= std_logic_vector(instruction_count);

end architecture beh;