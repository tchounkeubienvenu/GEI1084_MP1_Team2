library IEEE; use IEEE.STD_LOGIC_1164.all;

entity maindec is
  port(Op:             in  STD_LOGIC_VECTOR(1 downto 0);
       Funct5, Funct0: in  STD_LOGIC;
       L:              in  STD_LOGIC;
       Branch:         out STD_LOGIC;                     -- 1 : instruction B
       MemtoReg:       out STD_LOGIC;                     -- 1 : resultat = donnee lue en memoire
       MemW:           out STD_LOGIC;                     -- 1 : ecrire en memoire (STR)
       ALUSrc:         out STD_LOGIC;                     -- 1 : SrcB = ExtImm
       ImmSrc:         out STD_LOGIC_VECTOR(1 downto 0);  -- mode de Extend
       RegW:           out STD_LOGIC;                     -- 1 : ecrire dans le Register File
       RegSrc:         out STD_LOGIC_VECTOR(1 downto 0);  -- (0) : RA1 = 15 ; (1) : RA2 = Rd
       ALUOp:          out STD_LOGIC;                     -- 1 : traitement de donnees (DP)
       Link:           out STD_LOGIC);
end;

architecture behave of maindec is
begin
  process(Op, Funct5, Funct0, L) begin
    -- 1) valeurs par defaut sures : aucune ecriture, aucun saut, addition.
    --    Les X (don't care) de la table prennent aussi ces valeurs (0).
    Branch <= '0'; MemtoReg <= '0'; MemW <= '0'; ALUSrc <= '0';
    ImmSrc <= "00"; RegW <= '0'; RegSrc <= "00"; ALUOp <= '0';
    Link <= '0';

    -- 2) on change seulement ce qui differe selon le type d'instruction
    case Op is
      when "00" =>                          -- traitement de donnees (ADD, SUB, AND, ORR)
        RegW  <= '1';                       -- le resultat va dans Rd
        ALUOp <= '1';                       -- le decodeur ALU lit Funct pour choisir l'operation
        if Funct5 = '1' then                -- DP Imm : 2e operande = Imm8 (ImmSrc = 00)
          ALUSrc <= '1';
        end if;                             -- DP Reg : 2e operande = Rm (ALUSrc = 0)

      when "01" =>                          -- memoire (LDR, STR)
        ALUSrc <= '1';                      -- adresse = Rn + Imm12
        ImmSrc <= "01";
        if Funct0 = '0' then                -- STR : ecrire Rd en memoire
          MemW   <= '1';
          RegSrc <= "10";                   -- RA2 = Rd (la donnee a stocker)
        else                                -- LDR : ecrire la donnee lue dans Rd
          MemtoReg <= '1';
          RegW     <= '1';
        end if;

      when "10" =>                          -- branchement B
        Branch <= '1';
        ALUSrc <= '1';                      -- cible = R15 + (Imm24 x 4)
        ImmSrc <= "10";
        RegSrc <= "01";                     -- RA1 = 15
        -- on garde l'adresse de retour dans R14
        if L='1' then
          Link <= '1';
          RegW <= '1';
        end if;

      when others =>                        -- Op = 11 : non supporte
        null;                               -- on garde les valeurs par defaut sures
    end case;
  end process;
end;
