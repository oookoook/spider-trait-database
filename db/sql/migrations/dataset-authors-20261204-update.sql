-- Run in a fresh mysql client against spider_traits_db during the write pause.
-- Generated from dataset-authors-20261204-normalized.tsv and the original export.
-- Only changed IDs are staged. Missing or modified rows block the entire update.
-- The original export omitted one trailing space stored on IDs 165 and 182.
SET NAMES utf8mb4;

CREATE TEMPORARY TABLE dataset_author_changes (
    id INT PRIMARY KEY,
    old_authors VARCHAR(1024),
    new_authors VARCHAR(1024)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO dataset_author_changes (id, old_authors, new_authors) VALUES
    (10, 'Černecká Ľ [0000-0002-8466-6488], Líznarová E, Michalko R, Pekár S [0000-0002-0197-5040], Sentenská L', 'Černecká Ľ [0000-0002-8466-6488] / Líznarová E / Michalko R / Pekár S [0000-0002-0197-5040] / Sentenská L'),
    (14, 'Entling M, Nentwig W [0000-0001-9682-8483]', 'Entling M / Nentwig W [0000-0001-9682-8483]'),
    (15, 'Mammola S [0000-0002-4471-9055], Cardoso P [0000-0001-8119-9960], Ribera C, Pavlek P, Isaia M [0000-0001-5434-2127]', 'Mammola S [0000-0002-4471-9055] / Cardoso P [0000-0001-8119-9960] / Ribera C / Pavlek P / Isaia M [0000-0001-5434-2127]'),
    (16, 'Mammola S [0000-0002-4471-9055], Piano E, Malard F, Vernon P, Isaia M [0000-0001-5434-2127]', 'Mammola S [0000-0002-4471-9055] / Piano E / Malard F / Vernon P / Isaia M [0000-0001-5434-2127]'),
    (18, 'Ivan M, Pekár S [0000-0002-0197-5040]', 'Ivan M / Pekár S [0000-0002-0197-5040]'),
    (26, 'Ivan M, Pekár S [0000-0002-0197-5040]', 'Ivan M / Pekár S [0000-0002-0197-5040]'),
    (52, 'Černecká Ľ [0000-0002-8466-6488], Líznarová E, Michalko R, Pekár S [0000-0002-0197-5040], Sentenská L', 'Černecká Ľ [0000-0002-8466-6488] / Líznarová E / Michalko R / Pekár S [0000-0002-0197-5040] / Sentenská L'),
    (55, 'Černecká Ľ [0000-0002-8466-6488], Líznarová E, Michalko R, Pekár S [0000-0002-0197-5040], Sentenská L', 'Černecká Ľ [0000-0002-8466-6488] / Líznarová E / Michalko R / Pekár S [0000-0002-0197-5040] / Sentenská L'),
    (58, 'Černecká Ľ [0000-0002-8466-6488], Líznarová E, Michalko R, Pekár S [0000-0002-0197-5040], Sentenská L', 'Černecká Ľ [0000-0002-8466-6488] / Líznarová E / Michalko R / Pekár S [0000-0002-0197-5040] / Sentenská L'),
    (60, 'Černecká Ľ [0000-0002-8466-6488], Líznarová E, Michalko R, Pekár S [0000-0002-0197-5040], Sentenská L', 'Černecká Ľ [0000-0002-8466-6488] / Líznarová E / Michalko R / Pekár S [0000-0002-0197-5040] / Sentenská L'),
    (70, 'Černecká Ľ [0000-0002-8466-6488], Líznarová E, Michalko R, Pekár S [0000-0002-0197-5040], Sentenská L', 'Černecká Ľ [0000-0002-8466-6488] / Líznarová E / Michalko R / Pekár S [0000-0002-0197-5040] / Sentenská L'),
    (76, 'Langlands P, Brennan K, Framenau V, Main B', 'Langlands P / Brennan K / Framenau V / Main B'),
    (77, 'Craig H, Piorkowski D, Nakagawa S, Kasumovic M, Blamires S', 'Craig H / Piorkowski D / Nakagawa S / Kasumovic M / Blamires S'),
    (79, 'Smith J, Emlen D, Pearson D, Wolff JO [0000-0003-2326-0326]', 'Smith J / Emlen D / Pearson D / Wolff, JO [0000-0003-2326-0326]'),
    (81, 'Buchar J, Růžička V, Černecká Ľ [0000-0002-8466-6488], Pekár S [0000-0002-0197-5040]', 'Buchar J / Růžička V / Černecká Ľ [0000-0002-8466-6488] / Pekár S [0000-0002-0197-5040]'),
    (82, 'Ameline C, Puzin C, Bowden J, Lambeets K, Vernon P, Pétillon J [0000-0002-7611-5133]', 'Ameline C / Puzin C / Bowden J / Lambeets K / Vernon P / Pétillon J [0000-0002-7611-5133]'),
    (86, 'Isaia M [0000-0001-5434-2127], Milano F, Mammola S [0000-0002-4471-9055]', 'Isaia M [0000-0001-5434-2127] / Milano F / Mammola S [0000-0002-4471-9055]'),
    (87, 'Milano F, Isaia M [0000-0001-5434-2127]', 'Milano F / Isaia M [0000-0001-5434-2127]'),
    (88, 'Ramírez MJ [0000-0002-0358-0130], Magalhaes ILF [0000-0003-3728-3270], Derkarabetian S, Ledford J, Griswold C, Wood H, Hedin M', 'Ramírez, MJ [0000-0002-0358-0130] / Magalhaes, ILF [0000-0003-3728-3270] / Derkarabetian S / Ledford J / Griswold C / Wood H / Hedin M'),
    (91, 'Isaia M [0000-0001-5434-2127], Piano E', 'Isaia M [0000-0001-5434-2127] / Piano E'),
    (92, 'Wolff JO [0000-0003-2326-0326], Eggs B, Ott N, Frost F, Ramírez MJ [0000-0002-0358-0130], Lowe L', 'Wolff, JO [0000-0003-2326-0326] / Eggs B / Ott N / Frost F / Ramírez, MJ [0000-0002-0358-0130] / Lowe L'),
    (95, 'Ceccarelli FS, Koch NM, Soto EM, Barone ML, Arnedo MA, Ramírez MJ [0000-0002-0358-0130]', 'Ceccarelli, FS / Koch, NM / Soto, EM / Barone, ML / Arnedo, MA / Ramírez, MJ [0000-0002-0358-0130]'),
    (96, 'Buchar J, Růžička V, Černecká Ľ [0000-0002-8466-6488], Pekár S [0000-0002-0197-5040]', 'Buchar J / Růžička V / Černecká Ľ [0000-0002-8466-6488] / Pekár S [0000-0002-0197-5040]'),
    (102, 'Černecká Ľ [0000-0002-8466-6488], Líznarová E, Michalko R, Pekár S [0000-0002-0197-5040], Sentenská L', 'Černecká Ľ [0000-0002-8466-6488] / Líznarová E / Michalko R / Pekár S [0000-0002-0197-5040] / Sentenská L'),
    (104, 'Černecká Ľ [0000-0002-8466-6488], Líznarová E, Michalko R, Pekár S [0000-0002-0197-5040], Sentenská L', 'Černecká Ľ [0000-0002-8466-6488] / Líznarová E / Michalko R / Pekár S [0000-0002-0197-5040] / Sentenská L'),
    (106, ' Nicolosi G, Isaia M [0000-0001-5434-2127]', 'Nicolosi G / Isaia M [0000-0001-5434-2127]'),
    (109, 'Piano E, Isaia M [0000-0001-5434-2127]', 'Piano E / Isaia M [0000-0001-5434-2127]'),
    (110, 'Černecká Ľ [0000-0002-8466-6488], Líznarová E, Michalko R, Pekár S [0000-0002-0197-5040], Sentenská L', 'Černecká Ľ [0000-0002-8466-6488] / Líznarová E / Michalko R / Pekár S [0000-0002-0197-5040] / Sentenská L'),
    (113, 'Ridel A, Privet K [0000-0001-9397-504X], Lafage D, Pétillon J [0000-0002-7611-5133]', 'Ridel A / Privet K [0000-0001-9397-504X] / Lafage D / Pétillon J [0000-0002-7611-5133]'),
    (114, 'Gonçalves-Souza T [0000-0001-8471-7479], Romero GQ, Cottenie K', 'Gonçalves-Souza T [0000-0001-8471-7479] / Romero, GQ / Cottenie K'),
    (116, ' Buzatto BA [0000-0002-2711-0336] , Haeusler L, Tamang N', 'Buzatto, BA [0000-0002-2711-0336] / Haeusler L / Tamang N'),
    (124, 'Malumbres-Olarte J [0000-0002-6878-5719], Crespo L, Fannes W', 'Malumbres-Olarte J [0000-0002-6878-5719] / Crespo L / Fannes W'),
    (126, 'Djoudi EA, Mahaieu S, Pétillon J [0000-0002-7611-5133]', 'Djoudi, EA / Mahaieu S / Pétillon J [0000-0002-7611-5133]'),
    (139, 'Enciso A, García L [0000-0001-8882-6226]', 'Enciso A / García L [0000-0001-8882-6226]'),
    (140, 'Černecká Ľ [0000-0002-8466-6488], Líznarová E, Michalko R, Pekár S [0000-0002-0197-5040], Sentenská L', 'Černecká Ľ [0000-0002-8466-6488] / Líznarová E / Michalko R / Pekár S [0000-0002-0197-5040] / Sentenská L'),
    (141, 'Munévar A, Cardoso P [0000-0001-8119-9960], Piñanez Espejo YMG, Zurita GA', 'Munévar A / Cardoso P [0000-0001-8119-9960] / Piñanez Espejo, YMG / Zurita, GA'),
    (147, ' Michalik P [0000-0003-2459-9153], Ramirez MJ', 'Michalik P [0000-0003-2459-9153] / Ramirez, MJ'),
    (152, 'Magalhaes ILF [0000-0003-3728-3270]', 'Magalhaes, ILF [0000-0003-3728-3270]'),
    (153, 'Michálek O, Pekár S [0000-0002-0197-5040]', 'Michálek O / Pekár S [0000-0002-0197-5040]'),
    (155, 'Macías-Hernández N [0000-0003-4759-3619], Ramos C, Domènech M, Febles S, Santos I, Arnedo MA, Borges PAV, Emerson BC, Cardoso P [0000-0001-8119-9960]', 'Macías-Hernández N [0000-0003-4759-3619] / Ramos C / Domènech M / Febles S / Santos I / Arnedo, MA / Borges, PAV / Emerson, BC / Cardoso P [0000-0001-8119-9960]'),
    (156, 'Černecká Ľ [0000-0002-8466-6488], Líznarová E, Michalko R, Pekár S [0000-0002-0197-5040], Sentenská L', 'Černecká Ľ [0000-0002-8466-6488] / Líznarová E / Michalko R / Pekár S [0000-0002-0197-5040] / Sentenská L'),
    (160, 'Milano F, Blick T, Chatzaki M, Fukushima CS, Gajdoš P, Gibbons AT, Henriques S, Macías-Hernández N [0000-0003-4759-3619], Mammola S [0000-0002-4471-9055], Nentwig W [0000-0001-9682-8483], Nolan M, Pétillon J [0000-0002-7611-5133], Polchaninova N, Řezáč M [0000-0003-4373-7064], Sandström J, Smith H, Wiśniewski K, Cardoso P [0000-0001-8119-9960], Isaia M [0000-0001-5434-2127]', 'Milano F / Blick T / Chatzaki M / Fukushima, CS / Gajdoš P / Gibbons, AT / Henriques S / Macías-Hernández N [0000-0003-4759-3619] / Mammola S [0000-0002-4471-9055] / Nentwig W [0000-0001-9682-8483] / Nolan M / Pétillon J [0000-0002-7611-5133] / Polchaninova N / Řezáč M [0000-0003-4373-7064] / Sandström J / Smith H / Wiśniewski K / Cardoso P [0000-0001-8119-9960] / Isaia M [0000-0001-5434-2127]'),
    (162, 'Milano F, Blick T, Chatzaki M, Fukushima CS, Gajdoš P, Gibbons AT, Henriques S, Macías-Hernández N [0000-0003-4759-3619], Mammola S [0000-0002-4471-9055], Nentwig W [0000-0001-9682-8483], Nolan M, Pétillon J [0000-0002-7611-5133], Polchaninova N, Řezáč M [0000-0003-4373-7064], Sandström J, Smith H, Wiśniewski K, Cardoso P [0000-0001-8119-9960], Isaia M [0000-0001-5434-2127]', 'Milano F / Blick T / Chatzaki M / Fukushima, CS / Gajdoš P / Gibbons, AT / Henriques S / Macías-Hernández N [0000-0003-4759-3619] / Mammola S [0000-0002-4471-9055] / Nentwig W [0000-0001-9682-8483] / Nolan M / Pétillon J [0000-0002-7611-5133] / Polchaninova N / Řezáč M [0000-0003-4373-7064] / Sandström J / Smith H / Wiśniewski K / Cardoso P [0000-0001-8119-9960] / Isaia M [0000-0001-5434-2127]'),
    (164, 'Martišová M, Pekár S [0000-0002-0197-5040]', 'Martišová M / Pekár S [0000-0002-0197-5040]'),
    (165, CONCAT('Martišová M, Pekár S [0000-0002-0197-5040]', ' '), 'Martišová M / Pekár S [0000-0002-0197-5040]'),
    (166, 'Martišová M, Pekár S [0000-0002-0197-5040]', 'Martišová M / Pekár S [0000-0002-0197-5040]'),
    (167, 'Martišová M, Pekár S [0000-0002-0197-5040]', 'Martišová M / Pekár S [0000-0002-0197-5040]'),
    (170, 'Martišová M, Pekár S [0000-0002-0197-5040]', 'Martišová M / Pekár S [0000-0002-0197-5040]'),
    (171, 'Martišová M, Pekár S [0000-0002-0197-5040]', 'Martišová M / Pekár S [0000-0002-0197-5040]'),
    (173, 'Macías-Hernández N [0000-0003-4759-3619], Ramos C, Domènech M, Febles S, Santos I, Arnedo MA, Borges PAV, Emerson BC, Cardoso P [0000-0001-8119-9960]', 'Macías-Hernández N [0000-0003-4759-3619] / Ramos C / Domènech M / Febles S / Santos I / Arnedo, MA / Borges, PAV / Emerson, BC / Cardoso P [0000-0001-8119-9960]'),
    (174, 'Wolff JO [0000-0003-2326-0326]', 'Wolff, JO [0000-0003-2326-0326]'),
    (175, 'Isaia M [0000-0001-5434-2127], Mammola S [0000-0002-4471-9055]', 'Isaia M [0000-0001-5434-2127] / Mammola S [0000-0002-4471-9055]'),
    (176, 'Huber BA, Eberle J, Pekár S [0000-0002-0197-5040]', 'Huber, BA / Eberle J / Pekár S [0000-0002-0197-5040]'),
    (179, 'Mammola S [0000-0002-4471-9055], Pavlek P, Huber BA, Isaia M [0000-0001-5434-2127], Ballarin F,  Tolve M, Čupić I, Hesselberg T, Lunghi E, Mouron S, Graco Roza C, Cardoso P [0000-0001-8119-9960]', 'Mammola S [0000-0002-4471-9055] / Pavlek P / Huber, BA / Isaia M [0000-0001-5434-2127] / Ballarin F / Tolve M / Čupić I / Hesselberg T / Lunghi E / Mouron S / Graco Roza C / Cardoso P [0000-0001-8119-9960]'),
    (182, CONCAT('Pekár S [0000-0002-0197-5040], Merckx T', ' '), 'Pekár S [0000-0002-0197-5040] / Merckx T'),
    (184, 'Tůma M, Pekár S [0000-0002-0197-5040]', 'Tůma M / Pekár S [0000-0002-0197-5040]'),
    (185, 'Wolff JO [0000-0003-2326-0326], Wierucka K, Paterno G, Coddington JA, Hormiga G, Kelly MBJ, Herberstein M, Ramírez MJ [0000-0002-0358-0130]', 'Wolff, JO [0000-0003-2326-0326] / Wierucka K / Paterno G / Coddington, JA / Hormiga G / Kelly, MBJ / Herberstein M / Ramírez, MJ [0000-0002-0358-0130]'),
    (186, 'Rothová H, Pekár S [0000-0002-0197-5040]', 'Rothová H / Pekár S [0000-0002-0197-5040]'),
    (187, 'Pekár S [0000-0002-0197-5040], Sentenská L, Šedo O', 'Pekár S [0000-0002-0197-5040] / Sentenská L / Šedo O'),
    (188, 'Rothová H (Charles University), Pekár S [0000-0002-0197-5040] (Masaryk University)', 'Rothová H (Charles University) / Pekár S [0000-0002-0197-5040] (Masaryk University)'),
    (189, 'Mrozek J, Pekar S [0000-0002-0197-5040] (Masaryk University)', 'Mrozek J / Pekar S [0000-0002-0197-5040] (Masaryk University)'),
    (191, 'Rothová H (Charles University), Pekár S [0000-0002-0197-5040] (Masaryk University)', 'Rothová H (Charles University) / Pekár S [0000-0002-0197-5040] (Masaryk University)'),
    (194, 'Jonas Wolff [[0000-0003-2326-0326]] (University of Greifswald), Marie E Herberstein (Macquarie University), Donald James McLean (Macquarie University), Kaitlyn Smith (Macquarie University)', 'Jonas Wolff [0000-0003-2326-0326] (University of Greifswald) / Marie E Herberstein (Macquarie University) / Donald James McLean (Macquarie University) / Kaitlyn Smith (Macquarie University)'),
    (195, 'Marco Isaia [0000-0001-5434-2127] (Università degli Studi di Torino), Miquel A Arnedo [0000-0003-1402-4727] (Universitat de Barcelona)', 'Marco Isaia [0000-0001-5434-2127] (Università degli Studi di Torino) / Miquel A Arnedo [0000-0003-1402-4727] (Universitat de Barcelona)'),
    (199, 'Donald J. McLean [0000-0001-6229-7063] (Department of Biological Sciences, Macquarie University, Sydney, New South Wales 2109, Australia), Marie E. Herberstein [0000-0001-5071-2952] (Department of Biological Sciences, Macquarie University, Sydney, New South Wales 2109, Australia)', 'Donald J. McLean [0000-0001-6229-7063] (Department of Biological Sciences, Macquarie University, Sydney, New South Wales 2109, Australia) / Marie E. Herberstein [0000-0001-5071-2952] (Department of Biological Sciences, Macquarie University, Sydney, New South Wales 2109, Australia)'),
    (200, 'Lili Shao [0000-0002-6768-9610] (Chinese Academy of Sciences), Zhe Zhao (Chinese Academy of Sciences), Shuqiang Li (Chinese Academy of Sciences)', 'Lili Shao [0000-0002-6768-9610] (Chinese Academy of Sciences) / Zhe Zhao (Chinese Academy of Sciences) / Shuqiang Li (Chinese Academy of Sciences)'),
    (206, 'Adam Kučera (MU), Stano Pekár [0000-0002-0197-5040]', 'Adam Kučera (MU) / Stano Pekár [0000-0002-0197-5040]'),
    (218, 'Jens Schirmel, Irmgard Blindow, Sascha Buchholz', 'Jens Schirmel / Irmgard Blindow / Sascha Buchholz'),
    (220, 'Stano Pekar [0000-0002-0197-5040] (Masaryk University), Radek Michalko [0000-0003-0831-0823] (Mendel University in Brno), Vladimir Sustr [0000-0003-2983-1855] (Biology Centre CAS)', 'Stano Pekar [0000-0002-0197-5040] (Masaryk University) / Radek Michalko [0000-0003-0831-0823] (Mendel University in Brno) / Vladimir Sustr [0000-0003-2983-1855] (Biology Centre CAS)'),
    (224, 'Monasadat Hosseini [0009-0002-3770-2869] (University of Debrecen), Oscar Miranda [0000-0003-4220-2957] (University of Debrecen)', 'Monasadat Hosseini [0009-0002-3770-2869] (University of Debrecen) / Oscar Miranda [0000-0003-4220-2957] (University of Debrecen)'),
    (225, 'Monica M. Sheffer [0000-0002-6527-4198] (University of Greifswald), Brian Schulze [0000-0002-8547-957X] (University of Greifswald), Linda Zander (University of Greifswald), Gabriele Uhl [0000-0001-8758-7913] (University of Greifswald)', 'Monica M. Sheffer [0000-0002-6527-4198] (University of Greifswald) / Brian Schulze [0000-0002-8547-957X] (University of Greifswald) / Linda Zander (University of Greifswald) / Gabriele Uhl [0000-0001-8758-7913] (University of Greifswald)'),
    (226, 'Julian Eberhardt [0009-0003-8549-511X] (Karlsruhe Institute of Technology), Hubert Höfer [0000-0003-3962-151X] (State Museum of Natural History Karlsruhe), Viktoria A. W. Garau Valens (Karlsruhe University of Education), Martin Husemann [0000-0001-5536-6681] (Karlsruhe Institute of Technology)', 'Eberhardt, Julian [0009-0003-8549-511X] (Karlsruhe Institute of Technology) / Höfer, Hubert [0000-0003-3962-151X] (State Museum of Natural History Karlsruhe) / Garau Valens, Viktoria A. W. (Karlsruhe University of Education) / Husemann, Martin [0000-0001-5536-6681] (Karlsruhe Institute of Technology)'),
    (228, 'Simone, Yuri [0000-0001-7125-5033] (Department of Biology, University of Antwerp, Wilrijk, Belgium), Blasco-Aróstegui, Javier [0000-0003-4230-9375] (Department of Biology, City University of New York, New York, United States), Foerster, Stênio Ítalo Araújo [0000-0001-9639-9009] (Department of Ecology, Swedish University of Agricultural Sciences, Uppsala, Sweden)', 'Simone, Yuri [0000-0001-7125-5033] (Department of Biology, University of Antwerp, Wilrijk, Belgium) / Blasco-Aróstegui, Javier [0000-0003-4230-9375] (Department of Biology, City University of New York, New York, United States) / Foerster, Stênio Ítalo Araújo [0000-0001-9639-9009] (Department of Ecology, Swedish University of Agricultural Sciences, Uppsala, Sweden)'),
    (229, 'Mammola, Stefano   (Water Research Institute [0000-0002-4471-9055], National Research Council), Souza, Maysa Fernanda Villela Rezende  (Departamento de Ecologia e Conservação [0000-0003-3288-4405], Universidade Federal de Lavras), Isaia, Marco  (Department of Life Sciences and Systems Biology [0000-0001-5434-2127], University of Turin), Ferreira, Rodrigo Lopes (Departamento de Ecologia e Conservação [0000-0003-3288-4405], Universidade Federal de Lavras)', 'Mammola, Stefano [0000-0002-4471-9055] (Water Research Institute, National Research Council) / Souza, Maysa Fernanda Villela Rezende (Departamento de Ecologia e Conservação, Universidade Federal de Lavras) / Isaia, Marco [0000-0001-5434-2127] (Department of Life Sciences and Systems Biology, University of Turin) / Lopes Ferreira, Rodrigo [0000-0003-3288-4405] (Departamento de Ecologia e Conservação, Universidade Federal de Lavras)'),
    (231, 'Novak, Tone [0000-0002-1559-6375] (Department of Biology, Faculty of Natural Sciences and Mathematics, University of Maribor), Slana Novak, Ljuba [0000-0002-6257-9041] (Titov trg 2, 6230 Postojna), Kozel, Peter [0000-0002-1559-6375] (Department of Biology, Faculty of Natural Sciences and Mathematics, University of Maribor)', 'Novak, Tone (Department of Biology, Faculty of Natural Sciences and Mathematics, University of Maribor) / Slana Novak, Ljuba [0000-0002-6257-9041] (Titov trg 2, 6230 Postojna) / Kozel, Peter [0000-0002-1559-6375] (Department of Biology, Faculty of Natural Sciences and Mathematics, University of Maribor)'),
    (232, 'Domènech, Marc [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona), Lozano-Fernandez, Jesus [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)', 'Domènech, Marc [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona) / Lozano-Fernandez, Jesus [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)'),
    (233, 'Domènech, Marc [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona), Lozano-Fernandez, Jesus [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)', 'Domènech, Marc [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona) / Lozano-Fernandez, Jesus [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)'),
    (234, 'Domènech, Marc [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona), Lozano-Fernandez, Jesus [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)', 'Domènech, Marc [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona) / Lozano-Fernandez, Jesus [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)'),
    (235, 'Domènech, Marc  (Departament de Genètica [0000-0003-4352-5301], Microbiologia i Estadística, Universitat de Barcelona), Lozano-Fernandez, Jesus  (Departament de Genètica [0000-0003-3597-1221], Microbiologia i Estadística, Universitat de Barcelona)', 'Domènech, Marc [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona) / Lozano-Fernandez, Jesus [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)'),
    (236, 'Marc Domènech, (Departament de Genètica [0000-0003-4352-5301], Microbiologia i Estadística, Universitat de Barcelona), Jesus Lozano-Fernandez, (Departament de Genètica [0000-0003-3597-1221], Microbiologia i Estadística, Universitat de Barcelona)', 'Marc Domènech [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona) / Jesus Lozano-Fernandez [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)'),
    (237, 'Domènech, Marc (Departament de Genètica [0000-0003-4352-5301], Microbiologia i Estadística, Universitat de Barcelona), Lozano-Fernandez, Jesus (Departament de Genètica [0000-0003-3597-1221], Microbiologia i Estadística, Universitat de Barcelona)', 'Domènech, Marc [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona) / Lozano-Fernandez, Jesus [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)'),
    (238, 'Domènech, Marc  (Departament de Genètica [0000-0003-4352-5301], Microbiologia i Estadística, Universitat de Barcelona), Lozano-Fernandez, Jesus  (Departament de Genètica [0000-0003-3597-1221], Microbiologia i Estadística, Universitat de Barcelona)', 'Domènech, Marc [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona) / Lozano-Fernandez, Jesus [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)'),
    (239, 'Domènech, Marc [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona), Lozano-Fernandez, Jesus [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)', 'Domènech, Marc [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona) / Lozano-Fernandez, Jesus [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)'),
    (240, 'Domènech, Marc [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona), Lozano-Fernandez, Jesus [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)', 'Domènech, Marc [0000-0003-4352-5301] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona) / Lozano-Fernandez, Jesus [0000-0003-3597-1221] (Departament de Genètica, Microbiologia i Estadística, Universitat de Barcelona)'),
    (241, 'García Hernández, Luis Fernando  [0000-0001-8882-6226] (Centro Universitario Regional Noreste (CENUR Noreste), Universidad de la República)', 'García Hernández, Luis Fernando [0000-0001-8882-6226] (Centro Universitario Regional Noreste (CENUR Noreste), Universidad de la República)'),
    (242, 'Miranda, de Gustavo Silva [0000-0002-2895-9331 ] (Sam Noble Oklahoma Museum of Natural History, University of Oklahoma)', 'de Miranda, Gustavo Silva [0000-0002-2895-9331] (Sam Noble Oklahoma Museum of Natural History, University of Oklahoma)');

START TRANSACTION;

SELECT COUNT(*) INTO @author_conflicts
FROM dataset_author_changes AS c
LEFT JOIN dataset AS d ON d.id = c.id
WHERE d.id IS NULL
   OR NOT (CAST(CONVERT(d.authors USING utf8mb4) AS BINARY) <=> CAST(c.old_authors AS BINARY))
FOR UPDATE;

SELECT c.id, IF(d.id IS NULL, 'missing dataset', 'authors changed since export') AS conflict
FROM dataset_author_changes AS c
LEFT JOIN dataset AS d ON d.id = c.id
WHERE d.id IS NULL
   OR NOT (CAST(CONVERT(d.authors USING utf8mb4) AS BINARY) <=> CAST(c.old_authors AS BINARY))
FOR UPDATE;

UPDATE dataset AS d
JOIN dataset_author_changes AS c ON c.id = d.id
SET d.authors = c.new_authors
WHERE @author_conflicts = 0;

SELECT IF(@author_conflicts = 0, 'applied', 'blocked: no rows updated') AS status,
       ROW_COUNT() AS updated_rows, @author_conflicts AS conflicts;

COMMIT;
DROP TEMPORARY TABLE dataset_author_changes;
