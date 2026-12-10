
demo :-
    writeln('=== BLOQUE 0: Reset ==='),
    reiniciar_sesion,
    findall(S-R, sintomas:sintoma_reportado(S, R), L0),
    format('  base vacia: ~w~n', [L0]),

    writeln('=== BLOQUE 1: Base de conocimiento ==='),
    findall(C, causa(C, _, _), Cs),
    format('  causas: ~w~n', [Cs]),
    findall(S, sintoma(S), Ss),
    format('  sintomas: ~w~n', [Ss]),
    findall(C-Ss2-F, regla(C, Ss2, F), R),
    format('  reglas: ~w~n', [R]),
    findall(C, reparacion(C, _), Rs),
    format('  reparaciones: ~w~n', [Rs]),

    writeln('=== BLOQUE 2: NLP ==='),
    parsear_oracion("la máquina no prende", N1),
    format('  simple: ~w~n', [N1]),
    parsear_oracion("la laptop no enciende y el ventilador no gira", N2),
    format('  compuesta: ~w~n', [N2]),
    parsear_oracion("enciende pero no da video", N3),
    format('  pero: ~w~n', [N3]),

    writeln('=== BLOQUE 3: Reportar ==='),
    reportar_desde_texto("la computadora no prende y el ventilador no gira"),
    reportar_sintoma(no_hay_luz_encendida, si),
    reportar_sintoma("olor_a_quemado", si),
    resumen_respuestas,

    writeln('=== BLOQUE 4: Tres valores ==='),
    ( sintoma_confirmado(no_enciende)  -> R1 = true ; R1 = false ),
    format('  confirmado(no_enciende): ~w~n', [R1]),
    ( sintoma_descartado(no_enciende)  -> R2 = true ; R2 = false ),
    format('  descartado(no_enciende): ~w~n', [R2]),
    ( sintoma_desconocido(no_enciende) -> R3 = true ; R3 = false ),
    format('  desconocido(no_enciende): ~w~n', [R3]),
    reportar_sintoma(enciende_pero_no_da_video, desconocido),
    reportar_sintoma(no_hay_luz_encendida, no),
    format('  despues: no_hay_luz_encendida=no, enciende_pero=desconocido~n'),

    writeln('=== BLOQUE 5: Diagnostico ==='),
    mostrar_ranking_certeza,
    combinar(0.5, 0.5, C),
    format('  combinar(0.5,0.5)=~w~n', [C]),
    certeza_de(fuente_de_poder, F),
    format('  certeza_de(fuente_de_poder)=~w~n', [F]),

    writeln('=== BLOQUE 6: Explicaciones ==='),
    explicar(fuente_de_poder),
    explicar_por_que_no(memoria_ram),
    explicar_con_certeza(fuente_de_poder),

    writeln('=== BLOQUE 7: Razonamiento ==='),
    razonamiento,

    writeln('=== BLOQUE 8: Meta-interprete ==='),
    arbol_de(sospecha(fuente_de_poder)),

    writeln('=== BLOQUE 9: Contrafactual ==='),
    y_si(no_gira_ventilador, no),
    y_si(no_enciende, si),
    sugerencias_contrafactual,

    writeln('=== BLOQUE 10: Inverso ==='),
    mostrar_que_necesito_para(fuente_de_poder),
    sugerencias_inverso,

    writeln('=== BLOQUE 11: Reparacion ==='),
    guiar_reparacion(fuente_de_poder),

    writeln('=== BLOQUE 12: Persistencia ==='),
    guardar_sesion,
    reiniciar_sesion,
    cargar_sesion,
    findall(S-R2, sintomas:sintoma_reportado(S, R2), L1),
    format('  tras cargar: ~w~n', [L1]),

    writeln('=== BLOQUE 13: Ayuda ==='),
    ayuda,

    writeln('=== BLOQUE 14: Reset final ==='),
    reiniciar_sesion,
    findall(S-R3, sintomas:sintoma_reportado(S, R3), L2),
    format('  base final: ~w~n', [L2]),

    writeln('=== FIN DEMO ===').