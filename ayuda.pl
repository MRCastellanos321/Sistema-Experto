:- module(ayuda, [
    bienvenida/0,
    ayuda/0,
    ayuda/1,
    sugerencias/0,
    sugerencias_contrafactual/0
]).

:- use_module(library(lists), [member/2]).
:- use_module(interview).
:- use_module(certeza).
:- use_module('knowledge/Sintoms').
:- use_module(contrafactual).

bienvenida :-
    format('~n~n=== Sistema Experto de Diagnóstico de PC ===~n~n'),
    format('Puedes reportar síntomas de tres formas:~n~n'),
    format('  1) Entrevista guiada (el sistema pregunta todo):~n'),
    format('     ?- entrevistar(_).~n~n'),
    format('  2) Lenguaje natural:~n'),
    format('     ?- reportar_desde_texto("la computadora no prende").~n~n'),
    format('  3) Síntoma por síntoma:~n'),
    format('     ?- reportar_sintoma(no_enciende, si).~n~n'),
    format('Una vez reportados los síntomas, pide:~n~n'),
    format('  ?- mostrar_ranking_certeza.       % diagnóstico con certezas~n'),
    format('  ?- explicar_con_certeza(Causa).   % por qué X~n'),
    format('  ?- explicar_por_que_no(Causa).    % qué falta para confirmar~n'),
    format('  ?- y_si(Sintoma, Valor).          % explorar "¿y si...?"~n'),
     format('  ?- diagnosticar_con_reparacion.   % qué hacer~n~n'),
    format('Para más información:  ?- ayuda.~n'),
    format('Para un tema:   ?- ayuda(contrafactual).~n~n').
    %falta contrafactual
% Indice de ayuda
ayuda :-
    format('~n=== AYUDA — Sistema Experto de Diagnóstico de PC ===~n~n'),
    format('Temas disponibles (usa ?- ayuda(tema).):~n~n'),
    format('  entrada           Cómo reportar síntomas~n'),
    format('  diagnostico       Cómo ver el diagnóstico~n'),
    format('  explicacion       Por qué el sistema cree lo que cree~n'),
    format('  reparacion        Pasos de reparación~n'),
    format('  contrafactual     Explorar escenarios "¿y si...?"~n'),
    format('  inverso           ¿Qué necesito para diagnosticar X?~n'),
    format('  persistencia      Guardar / cargar sesión~n'),
    format('  web               API HTTP~n'),
    format('  ejemplo           Demo completa paso a paso~n~n').

ayuda(entrada) :-
    format('~n=== Reportar síntomas ===~n~n'),
    format('Tres formas:~n~n'),
    format('  entrevistar(_).                          % el sistema pregunta todo~n'),
    format('  reportar_desde_texto("la computadora no prende").  % NLP~n'),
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

 ayuda(inverso) :-
    format('~n=== Razonamiento inverso ===~n~n'),
    format('Dado un diagnóstico objetivo, muestra qué síntomas~n'),
    format('debes reportar (o cambiar) para activar esa causa.~n~n'),
    format('  que_necesito_para(fuente_de_poder, C).  % versión estructurada~n'),
    format('  mostrar_que_necesito_para(fuente_de_poder).  % narrativa~n'),
    format('  sugerencias_inverso.                     % causas con 1 cambio~n~n').

ayuda(Tema) :-
    \+ member(Tema, [entrada, diagnostico, explicacion, contrafactual, inverso,
                     reparacion, persistencia, web, ejemplo]),

    format('Tema "~w" no reconocido. Usa ?- ayuda. para el índice.~n', [Tema]).

% Sugerencias después de cada paso
sugerencias :-
    format('~n~w~n', ['--- ¿Qué puedes hacer ahora? ---']),
    format('  ?- mostrar_ranking_certeza.       % ver diagnóstico~n'),
    format('  ?- explicar_con_certeza(Causa).   % por qué~n'),
    format('  ?- y_si(Sintoma, Valor).          % explorar escenario~n'),
    format('  ?- diagnosticar_con_reparacion.   % qué hacer~n'),
    format('  ?- ayuda.                         % índice completo~n~n').


    sugerencias_contrafactual :-
        diagnostico_con_certeza(Actual),
        findall(Sintoma, sintoma(Sintoma), Sintomas),
        findall(Delta-Informacion-Sintoma-Valor,
                (   member(Sintoma, Sintomas),
                    member(Valor, [si, no, desconocido]),
                    \+ current_valor(Sintoma, Valor),     % solo cambios reales
                    y_si_delta_silencioso(Sintoma, Valor, Delta),
                    informacion_total(Actual, Delta, Informacion)
                ),
                Candidatos),
        predsort(por_info_desc, Candidatos, Ordenados),
        (   Ordenados = []
        ->  format('~nNo hay cambios informativos posibles: ya reportaste todo~n')
        ;   length(Ordenados, Total),
            Take is min(3, Total),
            length(Top, Take), append(Top, _, Ordenados),
            format('~n[?] Los cambios más informativos serían:~n~n'),
            forall(nth1(I, Top, _-Info-Sintoma-Valor),
                   format('  ~w. ~w = ~w    → cambia la certeza en ~2f~n',
                          [I, Sintoma, Valor, Info]))
        ).
    
    current_valor(S, V) :- sintomas:sintoma_reportado(S, V).
    y_si_delta_silencioso(S, V, Delta) :-
        catch(y_si(S, V, Delta), _, fail).
    informacion_total(Actual, Delta, Info) :-
        findall(D, (member(C-F, Actual),
                    (   member(desaparece(C-F2), Delta), F2 = F -> D is F
                    ;   member(aparece(C-F2), Delta), F2 = F     -> D is F
                    ;   member(cambia(C-_, F2), Delta)            -> D is abs(F - F2)
                    ;   D = 0.0 )),
               Ds),
        sum_list(Ds, Info).
    
    por_info_desc(Orden, _-I1-_-_, _-I2-_-_) :- compare(Orden, I2, I1).
