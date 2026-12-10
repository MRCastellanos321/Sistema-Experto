:- module(nlp, [
    parsear_oracion/2,
    reportar_desde_texto/1,
    reportar_desde_texto/2,
    oracion_de_ejemplo/1,
    registrar_sintomas/1
]).

:- use_module(library(dcg/basics), [blanks//0, string//1]).

%tokens que el parser reconoce
%artículos conectores y negación que estan en lenguaje natural y se consumen en l flujo
articulo --> [la]  ; [el]  ; [las]  ; [los]  ; [mi]  ; [una]  ; [un].
conector --> [y]   ; [e]   ; [',']    ; [;].
negacion --> [no]  ; [tampoco].

%DCG que reconoce el síntoma
sintoma(no_enciende) -->
    negacion, [prende] ; negacion, [enciende] ; negacion, [arranca].
sintoma(no_enciende) -->
    articulo, [laptop], negacion, [enciende].
sintoma(no_enciende) -->
    articulo, [maquina], negacion, [enciende].
sintoma(no_enciende) -->
    articulo, [computadora], negacion, [enciende].
sintoma(no_enciende) -->
    articulo, [laptop], negacion, [prende].
sintoma(no_enciende) -->
    articulo, [maquina], negacion, [prende].
sintoma(no_enciende) -->
    articulo, [computadora], negacion, [prende].
sintoma(no_enciende) -->
    articulo, [pc], negacion, [arranca].

sintoma(no_gira_ventilador) -->
    articulo, [ventilador], negacion, [gira].

sintoma(no_hay_luz_encendida) -->
    negacion, [hay], [luz].
sintoma(no_hay_luz_encendida) -->
    [sin], [luz].

sintoma(enciende_pero_no_da_video) -->
    [enciende], [pero], negacion, [da], [video].
sintoma(enciende_pero_no_da_video) -->
    [prende], [pero], [no], [video].

sintoma(olor_a_quemado) -->
    [hay], [olor], [a], [quemado].
sintoma(olor_a_quemado) -->
    [huele], [a], [quemado].

% oracion secuencia de síntomas unidos por conectores
oracion([S|Ss]) -->
    sintoma(S),
    resto_oracion(Ss).

resto_oracion([]) --> [].
resto_oracion(Ss) -->
    conector, sintoma(S),
    resto_oracion(RestoSs),
    { Ss = [S|RestoSs] }.
resto_oracion(Ss) -->
    conector,               %conector suelto (coma, "y" antes de nada)
    resto_oracion(Ss).

% parsear_oracion(+String, -Sintomas)
% tokeniza y aplica el DCG
parsear_oracion(Texto, Sintomas) :-
    normalizar_texto(Texto, Normalizado),          % ← nuevo
    atom_string(TextoAtom, Normalizado),
    atomic_list_concat(Tokens, ' ', TextoAtom),
    phrase(oracion(Sintomas), Tokens),
    Sintomas \= [].

%minúsculas + quitar tildes
normalizar_texto(Texto, Normalizado) :-
    string_lower(Texto, Min),
    string_codes(Min, Codes),
    maplist(quitar_tilde, Codes, Limpios),
    string_codes(Normalizado, Limpios).

quitar_tilde(0xC1, 0x61) :- !.   % Á -> a
quitar_tilde(0xC9, 0x65) :- !.   % É -> e
quitar_tilde(0xCD, 0x69) :- !.   % Í -> i
quitar_tilde(0xD3, 0x6F) :- !.   % Ó -> o
quitar_tilde(0xDA, 0x75) :- !.   % Ú -> u
quitar_tilde(0xE1, 0x61) :- !.   % á -> a
quitar_tilde(0xE9, 0x65) :- !.   % é -> e
quitar_tilde(0xED, 0x69) :- !.   % í -> i
quitar_tilde(0xF3, 0x6F) :- !.   % ó -> o
quitar_tilde(0xFA, 0x75) :- !.   % ú -> u
quitar_tilde(0xD1, 0x6E) :- !.   % Ñ -> n
quitar_tilde(0xF1, 0x6E) :- !.   % ñ -> n
quitar_tilde(C, C).

% registrar_sintomas(+Sintomas) guarda cada sintoma como 'si', sin duplicar, esto es para que en la web no se mezclen y mande basura
registrar_sintomas(Sintomas) :-
    forall(member(S, Sintomas),
           ( retractall(sintomas:sintoma_reportado(S, _)),
             assertz(sintomas:sintoma_reportado(S, si)) )).
% reportar_desde_texto es la que parsea y manda a la sesión
reportar_desde_texto(Texto) :-
    reportar_desde_texto(Texto, Sintomas),
    registrar_sintomas(Sintomas),
    format('~nReportados desde texto: ~w~n', [Sintomas]).

reportar_desde_texto(Texto, Sintomas) :-
    parsear_oracion(Texto, Sintomas).

% Ejemplos para demo
oracion_de_ejemplo('la máquina no prende y el ventilador no gira').
oracion_de_ejemplo('no hay luz y hay olor a quemado').
oracion_de_ejemplo('enciende pero no da video').