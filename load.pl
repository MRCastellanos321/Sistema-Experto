:- use_module('knowledge/hardware').
:- use_module('knowledge/Sintoms').
:- use_module('knowledge/explain').
:- use_module(interview).
:- use_module(certeza).
:- use_module(nlp).
:- use_module(ayuda).
:- use_module(contrafactual).
:- use_module(inverso).

:- initialization(bienvenida).
% diagnostico basico incio
diagnostico(Causas) :-
    findall(C, (sintoma_reportado(S, si), falla_por_sintoma(S, C)), Cs),
    sort(Cs, Causas).

    diagnostico_ordenado(CausasOrdenadas) :-
        diagnostico(Causas),
        predsort(comparar_por_severidad, Causas, CausasOrdenadas).
 
    comparar_por_severidad(Orden, C1, C2) :-
        causa(C1, Coste1, Sev1),
        causa(C2, Coste2, Sev2),
        prioridad(Sev1, P1),
        prioridad(Sev2, P2),
        (   P1 > P2 -> Orden = (<)  %mayor severidad primero
        ;   P1 < P2 -> Orden = (>)
        ;   compare(O, Coste1, Coste2),
            ( O == (=) -> compare(Orden, C1, C2) ; Orden = O )%menor coste si se empatan
            
        ).
    mostrar_ranking :-
        diagnostico_ordenado(Causas),
        format('~n=== Diagnóstico ordenado por severidad ===~n~n'),
        mostrar_causas(Causas, 1).
    
    mostrar_causas([], _).
    mostrar_causas([C|Cs], N) :-
        causa(C, Coste, Sev),
        format('~w. ~w  [severidad: ~w, coste estimado: ~w]~n',
               [N, C, Sev, Coste]),
        N2 is N + 1,
        mostrar_causas(Cs, N2).
    % Reparación guiada
    guiar_reparacion(Causa) :-
        reparacion(Causa, Pasos),
        format('~n=== Reparación para ~w ===~n', [Causa]),
        forall(member(Paso, Pasos),
               format('  * ~w~n', [Paso])).
    
    diagnostico_con_reparacion :-
        diagnostico_ordenado([PrimeraCausa|_]),
        format('~nCausa más prioritaria: ~w~n', [PrimeraCausa]),
        guiar_reparacion(PrimeraCausa).

     
        
        % Conveniencia para la demo
        explicar_diagnostico :-
            diagnostico_ordenado(Causas),
            forall(member(C, Causas), explicar(C)).
        
        arbol_de(Goal) :-
            ( probar(Goal, Arbol) ->
                mostrar_arbol(Arbol)
            ;
                format('No se pudo probar ~w~n', [Goal])
            ).
        