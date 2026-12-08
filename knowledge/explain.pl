
:- module(explain, [
    explicar/1,
    explicar_por_que_no/1,
    explicar_con_certeza/1,  
    probar/2,
    mostrar_arbol/1,
    sospecha/1,
    sospecha_activa/1,
    arbol_sld/1,
    razonamiento/0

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
resolver(Gs, N, Q) :-
    mostrar_resolvente(Gs, N),
    Gs = [G|Resto],          %  selección el de más a la izquierda
    N1 is N + 1,
    paso(G, Resto, N1, Q).
%predefinidos (>, is, \+ ...): se ejecutan como en metaV
paso(G, Resto, N, Q) :-
    por_dentro(G), !,
    (   \+ call(G)
    ->  indent(N), format('fail   (~w es falso)~n', [G]), fail
    ;   call(G),
        indent(N), format('[predefinido] ~w~n', [G]),
        resolver(Resto, N, Q)
    ).
%ninguna cláusula unifica con G => hoja fail
paso(G, _, N, _) :-
    \+ clause(G, _), !,
    indent(N), format('fail~n'), fail.
%una rama por cada cláusula que unifica (el retroceso recorre las demás)
paso(G, Resto, N, Q) :-
    functor(G, F, A), functor(H, F, A),   % H = cabeza "en blanco" del mismo predicado
    clause(H, Cuerpo, Ref),               % variante clause/2 da variables nuevas
    nth_clause(_, I, Ref),                % número de cláusula para la etiqueta
    \+ \+ G = H,                          % ¿unifica? sin dejar ligaduras
    siguiente_umg(K),
    indent(N), format('(~w~w) ~w :- ~w~n', [F, I, H, Cuerpo]),
    G = H,                                %aplicar el umg
    indent(N), format('UMG~w -> ~w~n', [K, G]),
    conj_a_lista(Cuerpo, Gs1),
    append(Gs1, Resto, Nuevo),            %nuevo resolvente cuerpo+resto
    resolver(Nuevo, N, Q).


por_dentro(G) :- predicate_property(G, built_in), !.
por_dentro(G) :- predicate_property(G, imported_from(lists)).  % member y append

siguiente_umg(K) :- nb_getval(umg, K0), K is K0 + 1, nb_setval(umg, K).

conj_a_lista(true, []) :- !.
conj_a_lista((A, B), L) :- !, conj_a_lista(A, LA), conj_a_lista(B, LB), append(LA, LB, L).
conj_a_lista(G, [G]).

lista_a_conj([G], G) :- !.
lista_a_conj([G|Gs], (G, C)) :- lista_a_conj(Gs, C).

mostrar_resolvente(Gs, N) :-
    lista_a_conj(Gs, C),
    indent(N), format(':- ~w.~n', [C]).

mostrar_src(Vars-Nombres, N) :-
    indent(N), write('□'),
    \+ \+ ( numbervars(Nombres, 0, _),    % las variables se escriben A, B...
            pares(Vars, Nombres, Pares),
            format('   SRC = {~w}~n', [Pares]) ).

pares([], [], []).
pares([V|Vs], [X|Xs], [V/X|Ps]) :- pares(Vs, Xs, Ps).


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

% razonamiento para imprimirle el arbol al usuario de forma entendible
razonamiento :-
    findall(C-Sintomas, regla(C, Sintomas, _), Reglas),
    length(Reglas, Total),
    format('~n=== Cómo razonó el sistema ===~n'),
    format('Tengo ~w reglas. Las pruebo en orden, una por una.~n', [Total]),
    forall(nth1(I, Reglas, C-Sintomas),
           narrar_regla(I, C, Sintomas)),
    conclusion.

narrar_regla(I, C, Sintomas) :-
    legible(C, Causa),
    maplist(legible, Sintomas, Textos),
    atomic_list_concat(Textos, ', ', Lista),
    format('~nRegla ~w: sospecho de "~w" si: ~w.~n', [I, Causa, Lista]),
    (   revisar(Sintomas)
    ->  format('   => Éxito: se cumple todo, "~w" es una causa posible.~n', [Causa])
    ;   format('   => Falla: descarto esta regla y vuelvo atrás a probar la siguiente.~n')
    ).

% revisar(+Sintomas): revisa uno por uno y se corta en el primero que no se cumple
revisar([]).
revisar([S|Resto]) :-
    legible(S, Texto),
    (   sintoma_reportado(S, si)
    ->  format('   - ¿~w? Sí, lo reportaste.~n', [Texto]),
        revisar(Resto)
    ;   motivo(S, Motivo),
        format('   - ¿~w? ~w~n', [Texto, Motivo]),
        fail
    ).

motivo(S, 'Respondiste que no.') :- sintoma_reportado(S, no), !.
motivo(S, 'Respondiste que no sabes: sin saberlo no puedo darlo por cierto.') :-
    sintoma_reportado(S, desconocido), !.
motivo(_, 'No lo reportaste: lo que no sé lo tomo como falso.').

conclusion :-
    findall(C, sospecha_activa(C), Cs0),
    sort(Cs0, Cs),
    (   Cs == []
    ->  format('~nConclusión: con lo que reportaste no puedo sospechar de ninguna causa.~n')
    ;   maplist(legible, Cs, Textos),
        atomic_list_concat(Textos, ', ', Lista),
        format('~nConclusión: causas posibles: ~w.~n', [Lista])
    ).

% legible(+Atomo, -Texto): no_gira_ventilador -> 'no gira ventilador'
legible(Atomo, Texto) :-
    atomic_list_concat(Partes, '_', Atomo),
    atomic_list_concat(Partes, ' ', Texto).