library IEEE; use IEEE.STD_LOGIC_1164.all; use IEEE.NUMERIC_STD.all;
use STD.TEXTIO.all;

entity tb_top_lab4 is
  generic(FICHIER_INSTR:   string := "../../../../Instructions.txt";
          FICHIER_ATTENDU: string := "../../../../ExpectedData.txt");
end;

architecture sim of tb_top_lab4 is
  signal CLK:   STD_LOGIC := '0';
  signal Reset: STD_LOGIC := '1';
  signal ALUResult, WriteData, PC, Instr, PCPlus8, Result: STD_LOGIC_VECTOR(31 downto 0);
  signal ALUFlags, Flags:                   STD_LOGIC_VECTOR(3 downto 0);
  signal FlagW, FlagWrite:                  STD_LOGIC_VECTOR(1 downto 0);
  signal CondEx, RegWrite, MemWrite, PCSrc: STD_LOGIC;
  signal ExpectedALUResult, ExpectedData:   STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
  signal fin: boolean := false;
  constant NOMS: string := "EQNECSCCMIPLVSVCHILSGELTGTLEAL--";   -- nom des 16 conditions, 2 lettres chacune
begin
  dut: entity work.top_lab4 generic map(FICHIER_INSTR)
       port map(CLK, Reset, ALUResult, WriteData, PC, Instr, PCPlus8, Result,
                ALUFlags, Flags, FlagW, FlagWrite, CondEx, RegWrite, MemWrite, PCSrc);

  CLK   <= not CLK after 5 ns when not fin;     -- periode 10 ns, fronts montants a 5, 15, 25 ns ...
  Reset <= '1', '0' after 22 ns;                -- reset de l'instructeur : 22 ns

  verif: process
    file     f: text open read_mode is FICHIER_ATTENDU;
    variable L, Lout: line;
    variable v: STD_LOGIC_VECTOR(63 downto 0);  -- les 64 bits d'une ligne
    variable nb, n, erreurs, k: integer := 0;
  begin
    while not endfile(f) loop
      readline(f, L);
      nb := 0;                                  -- on garde seulement les '0' et les '1' (ni '_', ni CR)
      for i in L'range loop
        if (L(i) = '0' or L(i) = '1') and nb < 64 then
          if L(i) = '1' then v(63 - nb) := '1'; else v(63 - nb) := '0'; end if;
          nb := nb + 1;
        end if;
      end loop;
      next when nb = 0;                         -- ligne vide : ignoree
      n := n + 1;
      ExpectedALUResult <= v(63 downto 32);     -- valeurs attendues affichees au debut du cycle
      ExpectedData      <= v(31 downto 0);
      if n = 1 then wait for 20 ns;             -- instruction 1 : verifiee a 20 ns
      else wait for 5 ns;                       -- instruction n : verifiee a 10 + 10n ns, au milieu du cycle
      end if;

      assert ALUResult = ExpectedALUResult
        report "Instruction " & integer'image(n) & " : ALUResult = " & to_hstring(ALUResult)
               & ", attendu " & to_hstring(ExpectedALUResult) severity error;
      assert WriteData = ExpectedData
        report "Instruction " & integer'image(n) & " : WriteData = " & to_hstring(WriteData)
               & ", attendu " & to_hstring(ExpectedData) severity error;

      write(Lout, string'("Instr " & integer'image(n) & " : PC=" & to_hstring(PC) & " Instr=" & to_hstring(Instr)
                & " | ALUResult=" & to_hstring(ALUResult) & " attendu " & to_hstring(ExpectedALUResult)
                & " | WriteData=" & to_hstring(WriteData) & " attendu " & to_hstring(ExpectedData)
                & " | NZCV=" & to_string(Flags) & " CondEx=" & to_string(CondEx)
                & " FlagWrite=" & to_string(FlagWrite) & " RegWrite=" & to_string(RegWrite)
                & " MemWrite=" & to_string(MemWrite) & " PCSrc=" & to_string(PCSrc)));
      if ALUResult = ExpectedALUResult and WriteData = ExpectedData then
        write(Lout, string'("  OK"));
      else
        write(Lout, string'("  ERREUR")); erreurs := erreurs + 1;
      end if;
      writeline(output, Lout);

      if Instr(31 downto 28) /= "1110" then     -- instruction conditionnelle : condition, flags et decision
        k := to_integer(unsigned(Instr(31 downto 28)));
        write(Lout, string'("   -> Instruction conditionnelle : Cond=" & to_string(Instr(31 downto 28))
                  & " (" & NOMS(2 * k + 1 to 2 * k + 2) & "), N=" & to_string(Flags(3))
                  & " Z=" & to_string(Flags(2)) & " C=" & to_string(Flags(1))
                  & " V=" & to_string(Flags(0)) & " -> CondEx=" & to_string(CondEx)));
        if CondEx = '1' then write(Lout, string'(" : instruction executee, ecritures autorisees"));
        else write(Lout, string'(" : instruction ignoree, ecritures bloquees")); end if;
        writeline(output, Lout);
      end if;

      wait for 5 ns;                            -- front montant suivant : instruction suivante
    end loop;
    wait for 5 ns;                              -- bilan a 220 ns

    report integer'image(n) & " instructions verifiees, " & integer'image(erreurs) & " erreur(s)";
    if erreurs = 0 then report "VALIDATION REUSSIE";
    else report "VALIDATION ECHOUEE" severity error; end if;
    fin <= true;
    wait;
  end process;
end;
