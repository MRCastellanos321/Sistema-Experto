
:- module(explain, [
    explicar/1,
    explicar_por_que_no/1,
    explicar_con_certeza/1,  
    probar/2,
    mostrar_arbol/1,
    sospecha/1 
]).
:- use_module(certeza).
:- use_module('knowledge/hardware').
:- use_module('knowledge/Sintoms').
explicar(Causa) :-
    findall(S, (falla_por_sintoma(S, Causa), sintomas:sintoma_reportado(S, si)), Soporte),
    ( Soporte = [] ->
        format('~n[?] No hay evidencia a favor de ~w.~n', [Causa])
    ;
        format('~n[?] ¿Por qué ~w?~n', [Causa]),
        format('    Porque se observan los síntomas:~n'),
        forall(member(S, Soporte), format('      - ~w~n', [S]))
    ).


explicar_por_que_no(Causa) :-
    findall(S, falla_por_sintoma(S, Causa), Indicativos),
    findall(S, (member(S, Indicativos), sintomas:sintoma_reportado(S, si)), Presentes),
    findall(S, (member(S, Indicativos), \+ sintomas:sintoma_reportado(S, si)), Ausentes),
    ( Presentes == [] ->
        format('[?] ~w No entra al diagnóstico: ninguno de sus síntomas indicativos (~w) fue reportado.~n',
               [Causa, Indicativos])
    ;
        format('[?] ~w Si entra al diagnóstico (presente: ~w).~n',
               [Causa, Presentes])
    ),
    ( Ausentes == [] -> true
    ; format('    Síntomas que lo reforzarían si aparecieran: ~w~n', [Ausentes])
    ).


% meta intérprete mínimo SLD con árbol de prueba
%probar(+Goal, -Arbol)
% Arbol ::= true | (Arbol, Arbol) | probado(Goal, Cuerpo, Arbol)
probar(true, true) :- !.
probar((A, B), (TA, TB)) :- !,
    probar(A, TA),
    probar(B, TB).
probar(Goal, probado(Goal, Cuerpo, SubArbol)) :-
    clause(Goal, Cuerpo),
    probar(Cuerpo, SubArbol).

% imprimir el arbol con indentacion

mostrar_arbol(Arbol) :- mostrar_arbol(Arbol, 0).

mostrar_arbol(true, _) :- !.
mostrar_arbol((A, B), N) :- !,
    mostrar_arbol(A, N),
    mostrar_arbol(B, N).
mostrar_arbol(probado(Goal, Cuerpo, Sub), N) :-
    indent(N),
    ( Cuerpo == true ->
        format('~w  (hecho)~n', [Goal])
    ;
        format('~w :-~n', [Goal]),
        N2 is N + 1,
        mostrar_arbol(Sub, N2)
    ).

indent(0) :- !.
indent(N) :- N > 0, write('    '), N1 is N - 1, indent(N1).

%regla que el intérprete puede rastrear para atras de forma limpia
 % (falla/1 va directo a causa/3 y produce un árbol trivial).
 sospecha(Causa) :-
 regla(Causa, _, _).
% sospecha_activa(C) C tiene alguna regla con todos sus síntomas en 'si'
%es lo mismo que hace certeza_de con forall pero escrito como recursión para así el árbol muestra dónde falla cada regla
sospecha_activa(C) :-
    regla(C, Sintomas, _),
    todos_reportados(Sintomas).

arbol_sld(Objetivo) :-
    nb_setval(umg, 0),                    % contador UMG1 UMG2 estc
    term_variables(Objetivo, Vars),       % variables de la consulta
    copy_term(Vars, Nombres),             %copias libres para mostrar el src
    (   resolver([Objetivo], 0, Vars-Nombres),
        fail                            %fuerza a recorrer todo el árbol
    ;   format('~n(fin del árbol)~n')
    ).


resolver([], N, Q) :- !,
  mostrar_src(Q, N).


todos_reportados([]).
todos_reportados([S|Ss]) :-
    sintoma_reportado(S, si),
    todos_reportados(Ss).
 explicar_con_certeza(Causa) :-
    certeza_de(Causa, Factor),
    format('~n[?] ¿Por qué ~w? (certeza: ~2f)~n', [Causa, Factor]),
    findall(Fi-Sintomas,
            ( regla(Causa, Sintomas, Fi),
              regla_dispara(Sintomas) ),
            Reglas),
    (   Reglas = []
    ->  format('    Ninguna regla activa.~n')
    ;   forall(member(Fi-Sintomas, Reglas),
               format('    * confianza ~2f vía ~w~n', [Fi, Sintomas]))
    ).

regla_dispara(Sintomas) :-
    forall(member(S, Sintomas), sintomas:sintoma_reportado(S, si)).