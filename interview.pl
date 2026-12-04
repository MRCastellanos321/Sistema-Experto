:- module(interview, [
    preguntar_sintoma/1,
    entrevistar/1,
    diagnostico_interactivo/1,
    reiniciar_sesion/0,
    resumen_respuestas/0,
    sintoma_confirmado/1,
    sintoma_descartado/1,
    sintoma_desconocido/1,
    sintoma_reportado/2
]).

:- use_module('knowledge/Sintoms').
:- use_module('knowledge/hardware').


%Lógica de tres valores
% sintoma/1 ahora es el síntoma está confirmado como presente
sintoma_confirmado(S) :-
    sintoma_reportado(S, si).

sintoma_descartado(S) :-
    sintoma_reportado(S, no).

sintoma_desconocido(S) :-
    sintoma_reportado(S, desconocido).

%reguntar de forma interactiva
preguntar_sintoma(S) :-
    sintoma_reportado(S, _), !.  % ya respondido: no repreguntar
preguntar_sintoma(S) :-
    format('~n¿~w? (s = sí / n = no / ? = no sé): '),
    read(Resp),
    (   Resp == s -> assertz(sintoma_reportado(S, si))
    ;   Resp == n -> assertz(sintoma_reportado(S, no))
    ;   Resp == '?' -> assertz(sintoma_reportado(S, desconocido))
    ;   format('  Respuesta inválida. Usá s, n o ?.~n'),
        preguntar_sintoma(S)           % repreguntar
    ).

%entrevista completa: pregunta todos los síntomas
entrevistar(Sintomas) :-
    findall(S, sintoma(S), Sintomas),   % del estático
    forall(member(S, Sintomas), preguntar_sintoma(S)).

%diagnostico usando SOLO lo confirmado
% un no sé" y un "no" se tratan igual a efectos de soporte la diferencia se usa en explicacion
diagnostico_interactivo(Causas) :-
    findall(C, (sintoma_reportado(S, si), falla_por_sintoma(S, C)), Cs),
    sort(Cs, Causas).

reiniciar_sesion :-
    retractall(sintomas:sintoma_reportado(_, _)).

% Resumen legible
resumen_respuestas :-
    format('~n=== Resumen de respuestas ===~n'),
    forall(sintoma_reportado(S, R),
           format('  ~w -> ~w~n', [S, R])).