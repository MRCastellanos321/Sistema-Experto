:- module(contrafactual, [
    y_si/2,
    y_si/3,
    mostrar_contrafactual/3,
    sugerencias_contrafactual/0
]).

:- use_module(certeza).
:- use_module('knowledge/hardware').
:- use_module('knowledge/Sintoms').

% y_si(+Sintoma, +NuevoValor) narrativo (imprime)
y_si(Sintoma, NuevoValor) :-
    y_si(Sintoma, NuevoValor, Delta),
    mostrar_contrafactual(Sintoma, NuevoValor, Delta),
    !.
% y_si(+Sintoma, +NuevoValor,-Delta) estructurado testable
y_si(Sintoma, NuevoValor, Delta) :-
    memberchk(NuevoValor, [si, no, desconocido]),
    diagnostico_con_certeza(Antes),
    setup_call_cleanup(
        aplicar_hipotesis(Sintoma, NuevoValor, Original),
        diagnostico_con_certeza(Despues),
        restaurar(Sintoma, Original)
    ),
    comparar_diagnosticos(Antes, Despues, Delta).

%Setup guarda valor original y aplica la hipótesis
aplicar_hipotesis(Sintoma, NuevoValor, Original) :-
    (   sintomas:sintoma_reportado(Sintoma, Viejo)
    ->  Original = reportado(Viejo)
    ;   Original = no_reportado
    ),
    retractall(sintomas:sintoma_reportado(Sintoma, _)),
    assertz(sintomas:sintoma_reportado(Sintoma, NuevoValor)).

%Cleanup restaura siempre sea éxito fallo excepcion
restaurar(Sintoma, reportado(Viejo)) :-
    retractall(sintomas:sintoma_reportado(Sintoma, _)),
    assertz(sintomas:sintoma_reportado(Sintoma, Viejo)).
restaurar(Sintoma, no_reportado) :-
    retractall(sintomas:sintoma_reportado(Sintoma, _)).

%comparación de diagnósticos
comparar_diagnosticos(Antes, Despues, Delta) :-
    findall(C, member(C-_, Antes),  CsA),
    findall(C, member(C-_, Despues), CsD),
    append(CsA, CsD, CsRaw),
    sort(CsRaw, Cs),
    findall(Cambio,
            ( member(C, Cs), comparar_causa(C, Antes, Despues, Cambio) ),
            Delta).

comparar_causa(C, Antes, Despues, Cambio) :-
    (   memberchk(C-F1, Antes)
    ->  (   memberchk(C-F2, Despues)
        ->  (   abs(F1 - F2) < 1.0e-9
            ->  Cambio = igual(C-F1)
            ;   Cambio = cambia(C-F1, F2))
        ;   Cambio = desaparece(C-F1))
    ;   memberchk(C-F2, Despues),
        Cambio = aparece(C-F2)
    ).


% Presentación narrativa
mostrar_contrafactual(Sintoma, NuevoValor, Delta) :-
    format('~n[?] ¿Y si ~w fuera "~w"?~n~n', [Sintoma, NuevoValor]),
    contexto(Sintoma, NuevoValor),
    nl,
    findall(Cb, (member(Cb, Delta), Cb \= igual(_)), Reales),
    (   Reales == []
    ->  format('   Sin cambios: el diagnóstico no depende de ese síntoma~n')
    ;   forall(member(Cb, Reales), mostrar_cambio(Cb))
    ),
    conclusion(Delta),
    !.
contexto(Sintoma, NuevoValor) :-
    (   sintomas:sintoma_reportado(Sintoma, Actual)
    ->  (   Actual == NuevoValor
        ->  format('   (Ya estaba en "~w": el escenario coincide con el actual)~n', [Actual])
        ;   format('   (Actualmente está en "~w")~n', [Actual]))
    ;   format('   (No estaba reportado)~n')
    ).

mostrar_cambio(aparece(C-F)) :-
    format('   + ~w APARECE COMO POSIBILIDAD(certeza ~2f)~n', [C, F]).

mostrar_cambio(desaparece(C-F)) :-
    format('   - ~w DESAPARECE COMO POSIBILIDAD (antes ~2f)~n', [C, F]).
mostrar_cambio(cambia(C-F1, F2)) :-
    format('   * ~w cambia: ~2f -> ~2f~n', [C, F1, F2]).
mostrar_cambio(igual(C-F)) :-
    format('   = ~w sin cambio (certeza ~2f)~n', [C, F]).
mostrar_cambio(Otro) :-
    format('   ? cambio desconocido: ~w~n', [Otro]).
conclusion(Delta) :-
    findall(C, member(aparece(C-_),    Delta), Ap),
    findall(C, member(desaparece(C-_), Delta), De),
    (   Ap == [], De == [] -> true
    ;   format('~n   Conclusión:~n'),
        (   Ap = [_|_] -> format('   - Nuevas hipótesis de posible problema: ~w~n', [Ap]) ; true ),
        ( De = [_|_] -> format('   - Hipótesis de posible problema descartadas: ~w~n', [De]) ; true )
    ).
    

%y ahora qué contrafactual vale más la pena?
sugerencias_contrafactual :-
    diagnostico_con_certeza(Actual),
    (   Actual == []
    ->  format('~nNo hay diagnóstico actual. Reporta síntomas primero~n')
    ;   findall(S, sintoma(S), Sintomas),
        findall(Sintoma-Valor-Info,
                ( member(Sintoma, Sintomas),
                  member(Valor, [si, no, desconocido]),
                  \+ sintomas:sintoma_reportado(Sintoma, Valor),
                  catch(y_si(Sintoma, Valor, Delta), _, fail),
                  informacion_total(Actual, Delta, Info),
                  Info > 0.0
                ),
                Candidatos),
        (   Candidatos == []
        ->  format('~nYa reportaste todos los síntomas posibles.~n')
        ;   predsort(por_info_desc, Candidatos, Ordenados),
            take(3, Ordenados, Top),
            format('~n[?] Los cambios más informativos serían:~n~n'),
            forall(nth1(I, Top, Sintoma-Valor-Info),
                     format('  ~w. ~w = ~w    -> variacion de certeza: ~2f~n',          
                          [I, Sintoma, Valor, Info])),
            Top = [STop-VTop-_|_],
            format('~nPrueba: ?- y_si(~w, ~w).~n', [STop, VTop])
        )
    ).

informacion_total(Actual, Delta, Info) :-
    findall(D, (member(C-F, Actual), cambio_valor(C, F, Delta, D)), Ds),
    sum_list(Ds, Info).

cambio_valor(C, F, Delta, D) :-
    (   member(desaparece(C-F), Delta)    -> D is F
    ;   member(cambia(C-F, F2), Delta)    -> D is abs(F - F2)
    ;   D = 0.0
    ).

por_info_desc(Orden, S1-V1-I1, S2-V2-I2) :-
    compare(O, I2, I1),
    ( O == (=) -> compare(Orden, S1-V1, S2-V2) ; Orden = O ).

take(0, _, []) :- !.
take(_, [], []) :- !.
take(N, [X|Xs], [X|Ys]) :- N > 0, N1 is N - 1, take(N1, Xs, Ys).