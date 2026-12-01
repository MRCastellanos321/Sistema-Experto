:- begin_tests(diagnostico).

:- use_module('../load.pl').

test(diagnostico_basico) :-
    diagnostico(Causas),
    assertion(member(fuente_de_poder, Causas)),
    assertion(member(memoria_ram, Causas)).

%prioridad según que tan grave
test(ranking_prioriza_alta_sobre_baja) :-
    diagnostico_ordenado(Causas),
    nth1(I1, Causas, fuente_de_poder),   % alta
    nth1(I2, Causas, cable_de_poder),    % baja
    assertion(I1 < I2).

%desempata por menor coste
test(ranking_desempata_por_coste) :-
    % fuente_de_poder (alta, 200) vs disco_duro (alta, 150)
    diagnostico_ordenado(Causas),
    nth1(I1, Causas, disco_duro),
    nth1(I2, Causas, fuente_de_poder),
    assertion(I1 < I2).
test(reparacion_existe_para_cada_causa) :-
    forall(causa(C, _, _), reparacion(C, _)).

:- end_tests(diagnostico).