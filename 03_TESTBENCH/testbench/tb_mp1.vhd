-- GEI1084 - Mini-projet 1 - Testbench de verification par suite de tests
-- Meme principe que tb_top_lab4 (horloge de 10 ns, reset de 22 ns, comparaison au milieu du cycle),
-- mais chaque cycle verifie 7 signaux : PC, ALUResult, WriteData, Flags, RegWrite, MemWrite, PCSrc.
-- Les valeurs attendues viennent d'un fichier texte a colonnes fixes (une ligne par cycle) :
--   ID(4) masque(7) PC ALUResult WriteData NZCV RW MW PS
-- L'ID relie chaque cycle a un test du guide (C1, S5, B6...) ; "--" = instruction de preparation.
-- Le masque dit quels champs comparer (1 = compare, 0 = ignore), dans l'ordre ci-dessus.
library IEEE; use IEEE.STD_LOGIC_1164.all;
use STD.TEXTIO.all;

entity tb_mp1 is
  generic(FICHIER_INSTR:   string := "../../../../CMP_instr.txt";
          FICHIER_ATTENDU: string := "../../../../CMP_attendu.txt";
          SUITE:           string := "CMP");
end;

architecture sim of tb_mp1 is
  component top_lab4
    generic(FICHIER_INSTR: string);
    port(CLK, Reset:  in  STD_LOGIC;
         ALUResult:   out STD_LOGIC_VECTOR(31 downto 0);
         WriteData:   out STD_LOGIC_VECTOR(31 downto 0);
         PC, Instr:   out STD_LOGIC_VECTOR(31 downto 0);
         PCPlus8:     out STD_LOGIC_VECTOR(31 downto 0);
         Result:      out STD_LOGIC_VECTOR(31 downto 0);
         ALUFlags:    out STD_LOGIC_VECTOR(3 downto 0);
         Flags:       out STD_LOGIC_VECTOR(3 downto 0);
         FlagW:       out STD_LOGIC_VECTOR(1 downto 0);
         FlagWrite:   out STD_LOGIC_VECTOR(1 downto 0);
         CondEx:      out STD_LOGIC;
         RegWrite:    out STD_LOGIC;
         MemWrite:    out STD_LOGIC;
         PCSrc:       out STD_LOGIC);
  end component;

  signal CLK:   STD_LOGIC := '0';
  signal Reset: STD_LOGIC := '1';
  signal ALUResult, WriteData, PC, Instr, PCPlus8, Result: STD_LOGIC_VECTOR(31 downto 0);
  signal ALUFlags, Flags:                STD_LOGIC_VECTOR(3 downto 0);
  signal FlagW, FlagWrite:               STD_LOGIC_VECTOR(1 downto 0);
  signal CondEx, RegWrite, MemWrite, PCSrc: STD_LOGIC;
  -- valeurs attendues du cycle courant (visibles dans le chronogramme)
  signal TestID: string(1 to 4) := "    ";
  signal ExpPC, ExpALUResult, ExpWriteData: STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
  signal ExpFlags: STD_LOGIC_VECTOR(3 downto 0) := "0000";
  signal ExpRegWrite, ExpMemWrite, ExpPCSrc: STD_LOGIC := '0';
  signal fin: boolean := false;

  function sans_dossier(nom: string) return string is
  begin
    for k in nom'high downto nom'low loop
      if nom(k) = '/' then return nom(k + 1 to nom'high); end if;
    end loop;
    return nom;
  end function;

  -- un chiffre hexadecimal en 4 bits
  function nib(c: character) return STD_LOGIC_VECTOR is
  begin
    case c is
      when '0' => return "0000"; when '1' => return "0001"; when '2' => return "0010";
      when '3' => return "0011"; when '4' => return "0100"; when '5' => return "0101";
      when '6' => return "0110"; when '7' => return "0111"; when '8' => return "1000";
      when '9' => return "1001"; when 'A' | 'a' => return "1010"; when 'B' | 'b' => return "1011";
      when 'C' | 'c' => return "1100"; when 'D' | 'd' => return "1101";
      when 'E' | 'e' => return "1110"; when 'F' | 'f' => return "1111";
      when others => return "XXXX";
    end case;
  end function;
  function bit_de(c: character) return STD_LOGIC is
  begin
    if c = '1' then return '1'; else return '0'; end if;
  end function;

  -- conversions pour la console (reprises de tb_top_lab4)
  function hex(v: STD_LOGIC_VECTOR) return string is
    constant C:  string(1 to 16) := "0123456789ABCDEF";
    constant nc: integer := v'length / 4;
    variable s:  string(1 to nc);
    variable q:  STD_LOGIC_VECTOR(3 downto 0);
    variable n:  integer;
  begin
    for k in 0 to nc - 1 loop
      q := v(v'left - 4 * k downto v'left - 4 * k - 3); n := 0;
      for b in 3 downto 0 loop
        n := 2 * n; if q(b) = '1' then n := n + 1; end if;
      end loop;
      if is_X(q) then s(k + 1) := 'X'; else s(k + 1) := C(n + 1); end if;
    end loop;
    return s;
  end function;
  function car(b: STD_LOGIC) return character is
  begin
    case b is
      when '0' => return '0'; when '1' => return '1'; when 'U' => return 'U';
      when 'X' => return 'X'; when others => return '?';
    end case;
  end function;
  function bin(v: STD_LOGIC_VECTOR) return string is
    variable s: string(1 to v'length);
  begin
    for k in 0 to v'length - 1 loop s(k + 1) := car(v(v'left - k)); end loop;
    return s;
  end function;
begin
  dut: top_lab4 generic map(FICHIER_INSTR)
                port map(CLK, Reset, ALUResult, WriteData, PC, Instr, PCPlus8, Result,
                         ALUFlags, Flags, FlagW, FlagWrite, CondEx, RegWrite, MemWrite, PCSrc);

  horloge: process is
  begin
    while not fin loop
      CLK <= '0'; wait for 5 ns;
      CLK <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  Reset <= '1', '0' after 22 ns;

  verif: process is
    file     f:     text;
    variable st:    FILE_OPEN_STATUS;
    variable L, Lout: line;
    variable s:     string(1 to 50);
    variable n, nb_err: integer := 0;
    variable masque: string(1 to 7);
    variable ePC, eALU, eWD: STD_LOGIC_VECTOR(31 downto 0);
    variable eF: STD_LOGIC_VECTOR(3 downto 0);
    variable eRW, eMW, ePS: STD_LOGIC;
    variable bon, b: boolean;
  begin
    FILE_OPEN(st, f, FICHIER_ATTENDU, READ_MODE);
    if st /= OPEN_OK then FILE_OPEN(st, f, "../../../" & sans_dossier(FICHIER_ATTENDU), READ_MODE); end if;
    if st /= OPEN_OK then FILE_OPEN(st, f, sans_dossier(FICHIER_ATTENDU), READ_MODE); end if;
    assert st = OPEN_OK
      report sans_dossier(FICHIER_ATTENDU) & " introuvable : le copier dans le dossier du projet, a cote du fichier .xpr"
      severity failure;
    if st /= OPEN_OK then fin <= true; wait; end if;

    write(Lout, string'("===== Suite " & SUITE & " ====="));
    writeline(output, Lout);

    while not endfile(f) loop
      readline(f, L);
      -- ligne vide, commentaire (#) ou trop courte : ignoree
      if L'length < 50 then deallocate(L); next; end if;
      if L(L'low) = '#' then deallocate(L); next; end if;
      for k in 1 to 50 loop s(k) := L(L'low + k - 1); end loop;
      deallocate(L);

      -- decodage des colonnes fixes
      masque := s(6 to 12);
      for k in 0 to 7 loop
        ePC(31 - 4 * k downto 28 - 4 * k)  := nib(s(14 + k));
        eALU(31 - 4 * k downto 28 - 4 * k) := nib(s(23 + k));
        eWD(31 - 4 * k downto 28 - 4 * k)  := nib(s(32 + k));
      end loop;
      for k in 0 to 3 loop eF(3 - k) := bit_de(s(41 + k)); end loop;
      eRW := bit_de(s(46)); eMW := bit_de(s(48)); ePS := bit_de(s(50));

      n := n + 1;
      TestID <= s(1 to 4);
      ExpPC <= ePC; ExpALUResult <= eALU; ExpWriteData <= eWD; ExpFlags <= eF;
      ExpRegWrite <= eRW; ExpMemWrite <= eMW; ExpPCSrc <= ePS;
      if n = 1 then wait for 20 ns; else wait for 5 ns; end if;   -- milieu du cycle

      -- comparaison des champs demandes par le masque
      bon := true;
      write(Lout, s(1 to 4) & string'(" cycle " & integer'image(n) & " : PC=" & hex(PC)
                  & " Instr=" & hex(Instr) & " ALUResult=" & hex(ALUResult)
                  & " WriteData=" & hex(WriteData) & " NZCV=" & bin(Flags)
                  & " CondEx=" & car(CondEx) & " RegWrite=" & car(RegWrite)
                  & " MemWrite=" & car(MemWrite) & " PCSrc=" & car(PCSrc)));
      b := masque(1) = '0' or PC = ePC;
      if not b then bon := false; write(Lout, string'(" | PC attendu " & hex(ePC))); end if;
      b := masque(2) = '0' or ALUResult = eALU;
      if not b then bon := false; write(Lout, string'(" | ALUResult attendu " & hex(eALU))); end if;
      b := masque(3) = '0' or WriteData = eWD;
      if not b then bon := false; write(Lout, string'(" | WriteData attendu " & hex(eWD))); end if;
      b := masque(4) = '0' or Flags = eF;
      if not b then bon := false; write(Lout, string'(" | NZCV attendu " & bin(eF))); end if;
      b := masque(5) = '0' or RegWrite = eRW;
      if not b then bon := false; write(Lout, string'(" | RegWrite attendu " & car(eRW))); end if;
      b := masque(6) = '0' or MemWrite = eMW;
      if not b then bon := false; write(Lout, string'(" | MemWrite attendu " & car(eMW))); end if;
      b := masque(7) = '0' or PCSrc = ePS;
      if not b then bon := false; write(Lout, string'(" | PCSrc attendu " & car(ePS))); end if;
      if bon then write(Lout, string'("  OK"));
      else write(Lout, string'("  ERREUR")); nb_err := nb_err + 1; end if;
      writeline(output, Lout);
      assert bon report s(1 to 4) & " cycle " & integer'image(n) & " : au moins un signal differe" severity error;

      wait for 5 ns;                                           -- front montant suivant
    end loop;
    file_close(f);
    wait for 5 ns;

    report "Suite " & SUITE & " : " & integer'image(n) & " cycles verifies, "
           & integer'image(nb_err) & " cycle(s) en erreur" severity note;
    if nb_err = 0 then report "Suite " & SUITE & " : VALIDATION REUSSIE" severity note;
    else report "Suite " & SUITE & " : VALIDATION ECHOUEE" severity error; end if;
    fin <= true;
    wait;
  end process;
end;
