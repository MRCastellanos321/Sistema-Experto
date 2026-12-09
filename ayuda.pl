:- module(ayuda, [
    bienvenida/0,
    ayuda/0,
    ayuda/1,
    sugerencias/0
    
]).

:- use_module(library(lists), [member/2]).
:- use_module(interview).
:- use_module(certeza).
:- use_module('knowledge/Sintoms').

bienvenida :-
    format('~n~n=== Sistema Experto de Diagnóstico de PC ===~n~n'),
    format('Puedes reportar síntomas de tres formas:~n~n'),
    format('  1) Entrevista guiada (el sistema pregunta todo):~n'),
    format('     ?- entrevistar(_).~n~n'),
    format('  2) Lenguaje natural:~n'),
    format('     ?- reportar_desde_texto("la compu no prende").~n~n'),
    format('  3) Síntoma por síntoma:~n'),
    format('     ?- reportar_sintoma(no_enciende, si).~n~n'),
    format('Una vez reportados los síntomas, pide:~n~n'),
    format('  ?- mostrar_ranking_certeza.       % diagnóstico con certezas~n'),
    format('  ?- explicar_con_certeza(Causa).   % por qué X~n'),
    format('  ?- explicar_por_que_no(Causa).    % qué falta para confirmar~n'),
     format('  ?- diagnosticar_con_reparacion.   % qué hacer~n~n'),
    format('Para más información:  ?- ayuda.~n'),
    format('Para un tema:   ?- ayuda(contrafactual).~n~n').

% Indice de ayuda
ayuda :-
    format('~n=== AYUDA — Sistema Experto de Diagnóstico de PC ===~n~n'),
    format('Temas disponibles (usa ?- ayuda(tema).):~n~n'),
    format('  entrada           Cómo reportar síntomas~n'),
    format('  diagnostico       Cómo ver el diagnóstico~n'),
    format('  explicacion       Por qué el sistema cree lo que cree~n'),
    format('  reparacion        Pasos de reparación~n'),
    format('  persistencia      Guardar / cargar sesión~n'),
    format('  web               API HTTP~n'),
    format('  ejemplo           Demo completa paso a paso~n~n').

ayuda(entrada) :-
    format('~n=== Reportar síntomas ===~n~n'),
    format('Tres formas:~n~n'),
    format('  entrevistar(_).                          % el sistema pregunta todo~n'),
    format('  reportar_desde_texto("la compu no prende").  % NLP~n'),
    format('  reportar_sintoma(no_enciende, si).       % granular~n~n'),
    format('Valores válidos: si | no | desconocido~n~n').

ayuda(diagnostico) :-
    format('~n=== Ver diagnóstico ===~n~n'),
    format('  mostrar_ranking_certeza.     % ranking con certeza MYCIN~n'),
    format('  mostrar_ranking.             % ranking por severidad~n'),
    format('  diagnostico_con_certeza(P).  % versión estructurada~n~n').

ayuda(explicacion) :-
    format('~n=== Explicaciones ===~n~n'),
    format('  explicar(Causa).              % síntomas que soportan Causa~n'),
    format('  explicar_por_que_no(Causa).   % qué falta para confirmarla~n'),
    format('  explicar_con_certeza(Causa).  % certeza + reglas activas~n'),
    format('  razonamiento.                 % narrativa humana del razonamiento~n'),
    format('  arbol_de(Goal).               % árbol SLD técnico~n~n').

ayuda(reparacion) :-
    format('~n=== Reparación ===~n~n'),
    format('  guiar_reparacion(Causa).         % pasos para Causa~n'),
    format('  diagnostico_con_reparacion.      % ranking + pasos de la top~n~n').

ayuda(persistencia) :-
    format('~n=== Persistencia ===~n~n'),
    format('  guardar_sesion.       % guarda a sesion.pl~n'),
    format('  cargar_sesion.        % carga desde sesion.pl~n'),
    format('  reiniciar_sesion.     % borra todo~n~n').

ayuda(web) :-
    format('~n=== Web ===~n~n'),
    format('  make web              % arranca servidor en :8080~n'),
    format('  GET  /sintomas        % lista de síntomas~n'),
    format('  GET  /diagnostico     % diagnóstico actual~n'),
    format('  POST /reportar        % {"sintoma":"...","valor":"..."}~n'),
    format('  POST /contrafactual   % {"sintoma":"...","valor":"..."}~n'),
    format('  POST /reset           % reinicia~n~n').

ayuda(ejemplo) :-
    format('~n=== Demo completa ===~n~n'),
    format('?- reiniciar_sesion.~n'),
    format('?- reportar_desde_texto("la compu no prende y el ventilador no gira").~n'),
    format('?- mostrar_ranking_certeza.~n'),
    format('?- explicar_con_certeza(fuente_de_poder).~n'),
    format('?- y_si(no_gira_ventilador, no).~n'),
    format('?- diagnosticar_con_reparacion.~n'),
    format('?- guardar_sesion.~n~n').

ayuda(Tema) :-
    \+ member(Tema, [entrada, diagnostico, explicacion,
                     reparacion, persistencia, web, ejemplo]),
    format('Tema "~w" no reconocido. Usá ?- ayuda. para el índice.~n', [Tema]).

% Sugerencias después de cada paso
sugerencias :-
    format('~n~w~n', ['--- ¿Qué puedes hacer ahora? ---']),
    format('  ?- mostrar_ranking_certeza.       % ver diagnóstico~n'),
    format('  ?- explicar_con_certeza(Causa).   % por qué~n'),
    format('  ?- y_si(Sintoma, Valor).          % explorar escenario~n'),
    format('  ?- diagnosticar_con_reparacion.   % qué hacer~n'),
    format('  ?- ayuda.                         % índice completo~n~n').

