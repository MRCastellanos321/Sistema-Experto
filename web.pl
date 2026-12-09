:- module(web, [
    iniciar_servidor/1,
    detener_servidor/0
]).

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/html_write)).
:- use_module(interview).
:- use_module(certeza).
:- use_module('knowledge/hardware.pl').
:- use_module('knowledge/Sintoms.pl').
:- use_module(nlp).
:- use_module(contrafactual).
:- use_module(inverso).


:- dynamic servidor_activo/1.

:- http_handler(root(.),           handle_index,       []).
:- http_handler(root(diagnostico), handle_diagnostico, []).
:- http_handler(root(sintomas),    handle_sintomas,    []).
:- http_handler(root(reportar),    handle_reportar,    []).
:- http_handler(root(reset),       handle_reset,       []).
:- http_handler(root(texto), handle_texto, [method(post)]).
:- http_handler(root(contrafactual), handle_contrafactual, []).
:- http_handler(root(necesito_para), handle_necesito_para, []).

iniciar_servidor(Puerto) :-
    http_server(http_dispatch, [port(Puerto)]),
    assertz(servidor_activo(Puerto)),
    format('Servidor en http://localhost:~w/~n', [Puerto]).

detener_servidor :-
    retract(servidor_activo(Puerto)), !,
    http_stop_server(Puerto, []),
    format('Servidor detenido~n').
detener_servidor :-
    format('No hay servidor activo~n').

handle_index(_Request) :-
    reply_html_page(
        title('Diagnóstico de PC'),
        [ h1('Sistema Experto de Diagnóstico de PC'),
          p('Endpoints:'),
          ul([ li('GET  /sintomas   — lista de síntomas'),
               li('GET  /diagnostico — diagnóstico actual con certezas'),
               li('POST /reportar   — {"sintoma":"...","valor":"si|no|desconocido"}'),
               li('POST /reset      — reinicia sesión') ])
        ]).

handle_sintomas(_Request) :-
    findall(S, sintoma(S), Lista),
    reply_json_dict(_{sintomas: Lista}).

handle_diagnostico(_Request) :-
    diagnostico_con_certeza(Pares),
    findall(_{causa: C, certeza: F, severidad: Sev, coste: Coste},
            ( member(C-F, Pares), causa(C, Coste, Sev) ),
            Resultado),
    reply_json_dict(_{diagnostico: Resultado}).

handle_reportar(Request) :-
    http_read_json_dict(Request, Dict),
    get_dict(sintoma, Dict, SintomaStr),
    get_dict(valor,   Dict, ValorStr),
    atom_string(Sintoma, SintomaStr),
    atom_string(Valor,   ValorStr),
    (   memberchk(Valor, [si, no, desconocido])
    ->   retractall(sintomas:sintoma_reportado(Sintoma, _)),
          assertz(sintomas:sintoma_reportado(Sintoma, Valor)),
        reply_json_dict(_{ok: true, sintoma: Sintoma, valor: Valor})
    ;   reply_json_dict(_{ok: false, error: "valor debe ser si|no|desconocido"},
                         [status(400)])
    ).
    
handle_texto(Request) :-
    http_read_json_dict(Request, Dict),
    (   get_dict(texto, Dict, Texto),
        reportar_desde_texto(Texto, Sintomas)
    ->  registrar_sintomas(Sintomas),
        reply_json_dict(_{ok: true, sintomas: Sintomas})
    ;   reply_json_dict(_{ok: false, error: "no se reconoció ningún síntoma"},
                        [status(400)])
    ).
handle_contrafactual(Request) :-
    http_read_json_dict(Request, Dict),
    get_dict(sintoma, Dict, SintomaStr),
    get_dict(valor,   Dict, ValorStr),
    atom_string(Sintoma, SintomaStr),
    atom_string(Valor,   ValorStr),
    (   memberchk(Valor, [si, no, desconocido]),
        catch(contrafactual:y_si(Sintoma, Valor, Delta), _, fail)
    ->  findall(D, formatear_cambio_cf(Delta, D), Cambios),
        reply_json_dict(_{ok: true, delta: Cambios})
    ;   reply_json_dict(_{ok: false, error: "argumentos inválidos"}, [status(400)])
    ).
handle_necesito_para(Request) :-
    http_read_json_dict(Request, Dict),
    get_dict(causa, Dict, CausaStr),
    atom_string(Causa, CausaStr),
    (   catch(inverso:que_necesito_para(Causa, Cambios), _, fail)
    ->  findall(_{sintoma: S, actual: A, necesario: N},
                member(cambio(S, A, N), Cambios),
                CambiosJSON),
        reply_json_dict(_{ok: true, causa: Causa, cambios: CambiosJSON})
    ;   reply_json_dict(_{ok: false, error: "causa desconocida o sin reglas"},
                         [status(400)])
    ).

formatear_cambio_cf(aparece(C-F),    _{tipo: aparece,    causa: C, antes: 0.0, despues: F}).
formatear_cambio_cf(desaparece(C-F), _{tipo: desaparece, causa: C, antes: F,   despues: 0.0}).
formatear_cambio_cf(cambia(C-F1,F2), _{tipo: cambia,     causa: C, antes: F1,  despues: F2}).
formatear_cambio_cf(igual(C-F),      _{tipo: igual,      causa: C, antes: F,   despues: F}).

handle_reset(_Request) :-
    reiniciar_sesion,
    reply_json_dict(_{ok: true, mensaje: "sesión reiniciada"}).
