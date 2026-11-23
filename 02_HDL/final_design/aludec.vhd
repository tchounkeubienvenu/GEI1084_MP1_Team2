library IEEE; use IEEE.STD_LOGIC_1164.all;

entity aludec is
  port(ALUOp:      in  STD_LOGIC;                      -- 1 : instruction DP
       Funct:      in  STD_LOGIC_VECTOR(4 downto 0);   -- Instr(24:20)
       ALUControl: out STD_LOGIC_VECTOR(1 downto 0);   -- 00 +, 01 -, 10 ET, 11 OU
       FlagW:      out STD_LOGIC_VECTOR(1 downto 0);
       NoWrite:    out STD_LOGIC);                     -- MP1 : 1 pour CMP (aucune ecriture dans Rd)
end;

architecture behave of aludec is
begin
  process(ALUOp, Funct) begin
    -- valeurs par defaut sures : addition, aucun flag a sauver.
    -- C'est aussi le cas ALUOp = 0 (LDR, STR, B) : on additionne une adresse.
    ALUControl <= "00";
    FlagW      <= "00";
    NoWrite    <= '0';                      -- MP1 : par defaut, l'instruction DP ecrit son resultat

    if ALUOp = '1' then
      case Funct(4 downto 1) is
        when "0100" => ALUControl <= "00"; FlagW <= Funct(0) & Funct(0);  -- ADD / ADDS : NZCV
        when "0010" => ALUControl <= "01"; FlagW <= Funct(0) & Funct(0);  -- SUB / SUBS : NZCV
        when "0000" => ALUControl <= "10"; FlagW <= Funct(0) & '0';       -- AND / ANDS : NZ
        when "1100" => ALUControl <= "11"; FlagW <= Funct(0) & '0';       -- ORR / ORRS : NZ
        when "1010" =>                                                   -- MP1 : CMP (S = 1)
          if Funct(0) = '1' then
            ALUControl <= "01";             -- meme soustraction que SUB : Rn - Src2
            FlagW      <= "11";             -- N, Z, C et V sont mis a jour
            NoWrite    <= '1';              -- le resultat n'est pas ecrit dans Rd
          end if;
        when others => null;                -- operation non supportee : valeurs par defaut
      end case;
    end if;
  end process;
end;
