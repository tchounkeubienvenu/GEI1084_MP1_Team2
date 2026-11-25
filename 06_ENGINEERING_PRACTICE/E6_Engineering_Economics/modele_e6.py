"""Modele de couts E6 - GEI1084 MP1 Equipe 2 (Blandine). Montants en USD."""
BOM = [  # (poste, piece, qte, prix_unitaire, statut, source)
 ("FPGA", "XC7A35T-1CPG236C (Artix-7, 33 280 cellules)", 1, 34.53, "recherché", "LCSC C1521738, palier 30+ (consulté nov. 2026) ; DigiKey/Newark 1 pc : 46,31 $"),
 ("Configuration", "Flash SPI 128 Mb IS25LP128F", 1, 1.27, "recherché", "LCSC IS25LP128F-JBLE, palier 1000+"),
 ("PCB", "4 couches FR-4, ~50 x 50 mm", 1, 0.60, "supposé", "70,6 $/m² (JLCPCB, lot 4 couches) x 0,0025 m² + panneau/chutes"),
 ("Alimentation", "3 x TLV62585 (1,0 / 1,8 / 3,3 V) + inductances + condensateurs", 1, 1.20, "recherché + supposé", "TLV62585 : 0,147 $ à 1000 (DigiKey US) ; L et C supposés"),
 ("Horloge", "Oscillateur 100 MHz", 1, 0.60, "supposé", "ordre de grandeur catalogue"),
 ("E/S", "Connecteurs, protection ESD, DEL, en-tête JTAG", 1, 1.00, "supposé", "ordre de grandeur catalogue"),
 ("Passifs", "~60 résistances/condensateurs", 1, 0.60, "supposé", "~0,01 $ pièce"),
 ("Assemblage", "Pose CMS dont BGA + inspection rayons X", 1, 2.74, "recherché + supposé", "rayons X 0,24 $/pc (501-1000 pcs, JLCPCB) + pose ~2,50 $ supposée"),
 ("Test/programmation", "Programmation flash + test fonctionnel (~2 min)", 1, 1.50, "supposé", "2 min à ~45 $/h de banc de test"),
 ("Divers", "Emballage, rebut ~2 %", 1, 0.80, "supposé", "2 % du BOM + emballage"),
]
RATE = 60.0
NRE_ENG = [  # activite, heures
 ("Nettoyage et durcissement du HDL du MP1 (code produit)", 120),
 ("Vérification : extension de la régression (REG, CMP, SHIFT, BL)", 100),
 ("Conception du PCB 4 couches (BGA, alimentation)", 80),
 ("Mise en service et débogage des prototypes", 60),
 ("Développement du test de production", 50),
 ("Documentation et dossier de fabrication", 30),
]
C_PROTO = [("2 révisions x 10 cartes assemblées (BGA)", 3000.0), ("Gabarit de test de production", 2000.0)]
C_TOOLS = [("Sondes JTAG, alimentation de labo, licences diverses", 1500.0), ("Certification/essais préliminaires (provision)", 500.0)]

def total_bom(bom): return sum(q*p for _,_,q,p,_,_ in bom)
H = sum(h for _,h in NRE_ENG); C_ENG = H*RATE
C_P = sum(c for _,c in C_PROTO); C_T = sum(c for _,c in C_TOOLS)
NRE = C_ENG + C_P + C_T
REC = total_bom(BOM)
if __name__ == "__main__":
    print(f"Heures {H}, C_eng {C_ENG:.0f}, proto {C_P:.0f}, outils {C_T:.0f}, NRE {NRE:.0f}")
    print(f"Recurrent {REC:.2f} ; FPGA = {34.53/REC*100:.1f} %")
    for N in (100,1000,5000): print(N, f"{REC:.2f} {NRE/N:.2f} {REC+NRE/N:.2f}")
    # alternatives : remplacement du FPGA
    for nom, prix, dnre in [("XC7A12T-1CPG238C (LCSC 1000+)",12.47,1500),("XC7S25-1CSGA225C (LCSC 100+)",16.37,3000),("LFE5U-25F (LCSC 100+)",7.39,9000)]:
        r = REC-34.53+prix
        print(nom, f"rec {r:.2f}", [f"{r+(NRE+dnre)/N:.2f}" for N in (100,1000,5000)])
    # sensibilite prix FPGA
    for p in (30,34.53,40,46.31): print("FPGA",p, f"{REC-34.53+p:.2f}")
    # cycle de vie 5 ans, 1000/an, recommandation XC7A12T
    rec12 = REC-34.53+12.47
    prod = 5000*rec12; maint = 5*40*RATE; support = 0.01*5000*50; redesign = 0.10*(NRE+1500)
    print(f"Cycle de vie : NRE {NRE+1500:.0f} prod {prod:.0f} maint {maint:.0f} support {support:.0f} redesign {redesign:.0f} total {NRE+1500+prod+maint+support+redesign:.0f}")
