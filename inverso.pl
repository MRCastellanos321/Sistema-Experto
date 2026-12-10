%esto responde que sintomas necesito para que el diagnostico sea x, es decir razonado de forma inversa

:- module(inverso, [
    que_necesito_para/2,
    mostrar_que_necesito_para/1,
    sugerencias_inverso/0
]).

:- use_module(certeza).
:- use_module('knowledge/hardware').
:- use_module('knowledge/Sintoms').

%dado un diagnóstico que quieres obtener, encuentra el conjunto minimo de cambios en los síntomas reportados que activan al menos una regla
% de causa con certeza >= umbral para q se obtenga
que_necesito_para(Causa, Cambios) :-
    findall(CambiosPropuesta,
             ( propuesta(Causa, CambiosPropuesta),
                verificar_propuesta(Causa, CambiosPropuesta) ),
            Soluciones),
    minimales(Soluciones, Minimales),
    (   Minimales = [Mejor|_]
    ->  Cambios = Mejor
    ;   Cambios = []
    ).
%para cada regla de causa la propuesta es todos sus síntomas en si y si alguno ya está en si, no se incluye.
propuesta(Causa, Cambios) :-
    regla(Causa, SintomasReq, _),
    findall(cambio(S, Actual, si),
            ( member(S, SintomasReq),
              ( sintomas:sintoma_reportado(S, Actual) -> true ; Actual = no_reportado ),
              Actual \== si ),
            Cambios).

%verificación, aplicar los cambios, esta o no activa la causa?
verificar_propuesta(Causa, Cambios) :-
    maplist(preparar_cambio, Cambios, Pares),
    setup_call_cleanup(
        aplicar_todos(Pares),
        ( certeza_de(Causa, F),
          F >= 0.5 ),
        restaurar_todos(Pares)
    ).

preparar_cambio(cambio(S, Actual, _), cambio(S, Actual)).

aplicar_todos(Pares) :-
    forall(member(cambio(S, _), Pares),
           retractall(sintomas:sintoma_reportado(S, _))),
    forall(member(cambio(S, _), Pares),
           assertz(sintomas:sintoma_reportado(S, si))).

restaurar_todos(Pares) :-
    forall(member(cambio(S, _), Pares),
           retractall(sintomas:sintoma_reportado(S, _))),
    forall(member(cambio(S, Actual), Pares),
           ( Actual \== no_reportado
           -> assertz(sintomas:sintoma_reportado(S, Actual))
           ; true )).

%para descartar propuestas que contengan a otras pq eso implica que son mas grandes
minimales(Soluciones, Minimales) :-
exclude(es_redundante(Soluciones), Soluciones, Minimales).

es_redundante(Otras, Cambios) :-
    member(Otra, Otras),
    Otra \== Cambios,
    subconjunto_propio(Otra, Cambios).

subconjunto_propio(A, B) :-
    length(A, La), length(B, Lb),
    La < Lb,
    forall(member(X, A), member(X, B)).

%presentación narrativa
mostrar_que_necesito_para(Causa) :-
    (   que_necesito_para(Causa, Cambios)
    ->  format('~n[?] ¿Qué necesitas para diagnosticar "~w"?~n~n', [Causa]),
        mostrar_contexto,
        nl,
    (   Cambios == []
    ->  format('   Ya esta activa: no requiere cambios.~n')
    ;   length(Cambios, N),
        format('   Cambios mínimos necesarios (~w):~n', [N]),
        forall(nth1(I, Cambios, cambio(S, Actual, Nuevo)),
               format('     ~w. ~w: ~w -> ~w~n', [I, S, Actual, Nuevo]))
    ),
    certeza_tras_cambios(Causa, Cambios, F),
    (   Cambios == []
    ->  format('~n   Certeza actual: ~2f~n', [F])
    ;   format('~n   Certeza resultante: ~2f~n', [F])
    )  
    ;   format('~n[?] Causa "~w" no tiene reglas definidas~n', [Causa])
    ).

mostrar_contexto :-
    findall(S-V, sintomas:sintoma_reportado(S, V), Reportados),
    (   Reportados == []
    ->  format('   (No hay síntomas reportados)~n')
    ;   format('   actualmente reportaste:~n'),
        forall(member(S-V, Reportados),
               format('     - ~w = ~w~n', [S, V]))
    ).

certeza_tras_cambios(Causa, Cambios, F) :-
    maplist(preparar_cambio, Cambios, Pares),
    setup_call_cleanup(
        aplicar_todos(Pares),
        certeza_de(Causa, F),
        restaurar_todos(Pares)
    ).
%las causas que puedo activar de un solo cambio
sugerencias_inverso :-
    findall(C, regla(C, _, _), CsRaw),
    sort(CsRaw, Causas),
    findall(Causa-Cambio,
             ( member(Causa, Causas),
              que_necesito_para(Causa, [Cambio]) ),
             Candidatos),
    (   Candidatos == []
     ->  format('~nNinguna causa se activa con un solo cambio.~n')
     ;   format('~n[?] Causas activables con un solo cambio:~n~n'),
        forall(member(Causa-cambio(S, Actual, Nuevo), Candidatos),
        format('  - ~w  <- ~w: ~w -> ~w~n', [Causa, S, Actual, Nuevo]))
     ).