
:- begin_tests(diagnostico, [setup(reiniciar_sesion)]).

test(diagnostico_basico) :-
    diagnostico(Causas),
    assertion(member(fuente_de_poder, Causas)),
    assertion(member(memoria_ram, Causas)).

%prioridad según que tan grave
test(ranking_prioriza_alta_sobre_baja) :-
    diagnostico_ordenado(Causas),
    nth1(I1, Causas, fuente_de_poder),   % alta
    nth1(I2, Causas, cable_de_poder),    % baja
    assertion(I1 < I2), !.
test(por_que_no_ausente_del_diagnostico) :-
    reiniciar_sesion,
    diagnostico_interactivo(Causas),
    assertion(\+ member(cable_de_poder, Causas)),
    !.
%desempata por menor coste
test(ranking_desempata_por_coste) :-
    % fuente_de_poder (alta, 200) vs disco_duro (alta, 150)
    diagnostico_ordenado(Causas),
    nth1(I1, Causas, disco_duro),
    nth1(I2, Causas, fuente_de_poder),
    assertion(I1 < I2), !.
test(reparacion_existe_para_cada_causa) :-
    forall(causa(C, _, _), reparacion(C, _)).

%  fuente_de_poder tiene 3 síntomas presentes
test(explicar_tiene_soporte) :-
    findall(S, (falla_por_sintoma(S, fuente_de_poder), sintoma(S)), Soporte),
    assertion(length(Soporte, 3)).

% Meta intérprete: probar/2 produce un arbol con clause/2
test(meta_interprete_produce_arbol) :-
    probar(sospecha(fuente_de_poder), Arbol),
    Arbol = probado(sospecha(fuente_de_poder), _, _),!.

% Meta interprete: falla/1 tambien se puede rastrear
test(meta_interprete_falla) :-
    probar(falla(fuente_de_poder), probado(falla(fuente_de_poder), _, _)).

    test(tres_valores_si_reporta) :-
        assertz(sintomas:sintoma_reportado(no_enciende, si)),
        assertion(sintoma_confirmado(no_enciende)),
        assertion(\+ sintoma_descartado(no_enciende)),
        !.
    
    test(tres_valores_desconocido) :-
        assertz(sintomas:sintoma_reportado(no_enciende, desconocido)),
        assertion(sintoma_desconocido(no_enciende)),
        assertion(\+ sintoma_confirmado(no_enciende)),
        assertion(\+ sintoma_descartado(no_enciende)),
        !.
    
    test(diagnostico_interactivo_usa_solo_si) :-
        assertz(sintomas:sintoma_reportado(no_enciende, si)),
        assertz(sintomas:sintoma_reportado(no_gira_ventilador, desconocido)),
        diagnostico_interactivo(Causas),
        assertion(member(fuente_de_poder, Causas)),
        !.
    
    test(reiniciar_sesion_limpia) :-
        assertz(sintomas:sintoma_reportado(no_enciende, si)),
        reiniciar_sesion,
        assertion(\+ sintomas:sintoma_reportado(_, _)),
        !.

:- end_tests(diagnostico).