:- module(interview, [
    preguntar_sintoma/1,
    entrevistar/1,
    diagnostico_interactivo/1,
    reiniciar_sesion/0,
    resumen_respuestas/0,
    sintoma_confirmado/1,
    sintoma_descartado/1,
    sintoma_desconocido/1,
    sintoma_reportado/2,
    guardar_sesion/0,
    guardar_sesion/1,
    cargar_sesion/0,
    cargar_sesion/1,
    reportar_sintoma/2
]).

:- use_module('knowledge/Sintoms').
:- use_module('knowledge/hardware').
:- use_module(nlp).

%Lógica de tres valores
% sintoma/1 ahora es el síntoma está confirmado como presente

sintoma_confirmado(S) :-
    sintomas:sintoma_reportado(S, si).

sintoma_descartado(S) :-
    sintomas:sintoma_reportado(S, no).

sintoma_desconocido(S) :-
    sintomas:sintoma_reportado(S, desconocido).
%reguntar de forma interactiva

preguntar_sintoma(S) :-
    sintomas:sintoma_reportado(S, _), !.

preguntar_sintoma(S) :-
    format('~n¿~w? (s = sí / n = no / ? = no sé): ', [S]),
    ttyflush,
    read_line_to_string(user_input, Linea),
    normalizar_respuesta(Linea, Resp),
    (   Resp == si          -> assertz(sintomas:sintoma_reportado(S, si))
    ;   Resp == no          -> assertz(sintomas:sintoma_reportado(S, no))
    ;   Resp == desconocido -> assertz(sintomas:sintoma_reportado(S, desconocido))
    ;   Linea == end_of_file ->
            format('~n  (fin de la entrada, se cancela la entrevista)~n', []),
            fail
    ;   format('  Respuesta inválida. Usa s, n o ?.~n'),
        preguntar_sintoma(S)
    ).

% para evitar que el usuario tenga que poner punto
normalizar_respuesta("s",  si) :- !.
normalizar_respuesta("S",  si) :- !.
normalizar_respuesta("si", si) :- !.
normalizar_respuesta("sí", si) :- !.
normalizar_respuesta("Si", si) :- !.
normalizar_respuesta("Sí", si) :- !.
normalizar_respuesta("n",  no) :- !.
normalizar_respuesta("N",  no) :- !.
normalizar_respuesta("no", no) :- !.
normalizar_respuesta("No", no) :- !.
normalizar_respuesta("?",  desconocido) :- !.
normalizar_respuesta("x",  desconocido) :- !.
normalizar_respuesta(_,    invalida).

%entrevista completa: pregunta todos los síntomas
entrevistar(Sintomas) :-
    findall(S, sintoma(S), Sintomas),   % del estático
    forall(member(S, Sintomas), preguntar_sintoma(S)).

%diagnostico usando SOLO lo confirmado
% un no sé" y un "no" se tratan igual a efectos de soporte la diferencia se usa en explicacion
diagnostico_interactivo(Causas) :-
    findall(C, (sintomas:sintoma_reportado(S, si), falla_por_sintoma(S, C)), Cs),
    sort(Cs, Causas).
reiniciar_sesion :-
    retractall(sintomas:sintoma_reportado(_, _)).

% Resumen legible
resumen_respuestas :-
    format('~n=== Resumen de respuestas ===~n'),
    forall(sintomas:sintoma_reportado(S, R),
           format('  ~w -> ~w~n', [S, R])).

           guardar_sesion :- guardar_sesion('sesion.pl').

           guardar_sesion(Archivo) :-
               setup_call_cleanup(
                   open(Archivo, write, Out),
                   volcar_sintomas(Out),
                   close(Out)
               ),
               format('Sesión guardada en ~w~n', [Archivo]).
           
           volcar_sintomas(Out) :-
               forall(sintomas:sintoma_reportado(S, R),
                      format(Out, 'sintoma_reportado(~q, ~q).~n', [S, R])).
           
           cargar_sesion :- cargar_sesion('sesion.pl').
           
           cargar_sesion(Archivo) :-
               (   exists_file(Archivo)
               ->  setup_call_cleanup(
                       open(Archivo, read, In),
                       leer_sintomas(In),
                       close(In)
                   ),
                   format('Sesión cargada desde ~w~n', [Archivo])
               ;   format('No existe el archivo ~w~n', [Archivo]),
                   fail
               ).
           
           leer_sintomas(In) :-
               read(In, Term),
               (   Term == end_of_file
               ->  true
               ;   Term = sintoma_reportado(S, R)
               ->  assertz(sintomas:sintoma_reportado(S, R)),
                   leer_sintomas(In)
               ;   leer_sintomas(In)     % ignora líneas que no matcheen
               ).

 %esto es para ayudar al usuario
 reportar_sintoma(S, V) :-
 (   is_list(S)
 ->  Sintomas = S
 ;   atom(S)
 ->  Sintomas = [S]
 ;   string(S)
 ->  atom_string(Atom, S),
     (   sintoma_valido(Atom)
     ->  Sintomas = [Atom]           % string que coincide con un átomo
     ;   (   catch(parsear_oracion(S, Parsed), _, fail)
         ->  Sintomas = Parsed        % lenguaje natural
         ;   format('Error: no pude interpretar "~w"~n', [S]), fail
         )
     )
 ;   format('Error: ~w no es síntoma ni texto~n', [S]), fail
 ),
 forall(member(S2, Sintomas),
        ( memberchk(V, [si, no, desconocido]),
          retractall(sintomas:sintoma_reportado(S2, _)),
          assertz(sintomas:sintoma_reportado(S2, V))
        )).

sintoma_valido(S) :-
 (   sintoma(S)
 ;   regla(_, Sintomas, _), member(S, Sintomas)
 ).

      