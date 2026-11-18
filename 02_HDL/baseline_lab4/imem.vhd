library IEEE; use IEEE.STD_LOGIC_1164.all; use IEEE.NUMERIC_STD.all;
use STD.TEXTIO.all;

entity imem is
  generic(FICHIER: string := "../../../../Instructions.txt");
  port(A:  in  STD_LOGIC_VECTOR(31 downto 0);    -- adresse en octets = PC
       RD: out STD_LOGIC_VECTOR(31 downto 0));   -- instruction lue (Instr)
end;

architecture behave of imem is
  type romtype is array (0 to 31) of STD_LOGIC_VECTOR(31 downto 0);

  -- nom du fichier sans les dossiers (ce qui suit le dernier '/'), pour les chemins de secours
  function sans_dossier(nom: string) return string is
  begin
    for k in nom'high downto nom'low loop
      if nom(k) = '/' then return nom(k + 1 to nom'high); end if;
    end loop;
    return nom;
  end function;

  -- lit le fichier une seule fois, au temps 0 de la simulation (appelee par le processus chargement)
  impure function charger(nom: string) return romtype is
    file     f:   text;
    variable st:  FILE_OPEN_STATUS;
    variable L:   line;
    variable rom: romtype := (others => (others => '0'));   -- mots non utilises = 0
    variable mot: STD_LOGIC_VECTOR(31 downto 0);
    variable nb, i: integer;
  begin
    FILE_OPEN(st, f, nom, READ_MODE);
    if st /= OPEN_OK then FILE_OPEN(st, f, "../../../" & sans_dossier(nom), READ_MODE); end if;
    if st /= OPEN_OK then FILE_OPEN(st, f, sans_dossier(nom), READ_MODE); end if;
    assert st = OPEN_OK
      report sans_dossier(nom) & " introuvable : le copier dans le dossier du projet, a cote du fichier .xpr"
      severity failure;
    if st /= OPEN_OK then return rom; end if;     -- securite : ne jamais lire un fichier non ouvert
    i := 0;
    while not endfile(f) and i < 32 loop
      readline(f, L);
      nb := 0;
      for k in L'range loop                       -- on garde seulement les '0' et les '1'
        if (L(k) = '0' or L(k) = '1') and nb < 32 then
          if L(k) = '1' then mot(31 - nb) := '1'; else mot(31 - nb) := '0'; end if;
          nb := nb + 1;
        end if;
      end loop;
      if nb = 32 then                             -- ligne valide : une instruction
        rom(i) := mot; i := i + 1;
      else
        assert nb = 0 report sans_dossier(nom) & " : ligne mal formee (il faut 32 bits)" severity error;
      end if;
      deallocate(L);
    end loop;
    file_close(f);
    return rom;
  end function;

  -- La ROM est un signal rempli au temps 0 par un processus, comme dans l'exemple HDL 7.15 du livre.
  -- (Une premiere version utilisait une constante, calculee a l'elaboration : dans Vivado 2022.2,
  --  la ROM restait alors a 0, sans message. La lecture au temps 0 par un processus evite ce probleme.)
  signal ROM: romtype := (others => (others => '0'));
begin
  chargement: process
  begin
    ROM <= charger(FICHIER);
    wait;                                         -- une seule fois
  end process;

  -- PC est en octets et avance de 4 : les 2 bits de poids faible valent toujours 00.
  -- Le numero du mot est donc A(6 downto 2) : 5 bits pour 32 mots.
  -- Avant le reset (t = 0), A peut valoir 'U' : on rend alors 0 (evite un avertissement en simulation).
  RD <= ROM(to_integer(unsigned(A(6 downto 2)))) when not is_X(A(6 downto 2)) else (others => '0');
end;
