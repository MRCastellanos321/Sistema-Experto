:- module(web, [
    iniciar_servidor/1,
    detener_servidor/0
]).

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).

:- use_module(interview).
:- use_module(certeza).
:- use_module('knowledge/hardware.pl').
:- use_module('knowledge/Sintoms.pl').

:- dynamic servidor_activo/1.

:- http_handler(root(.),           handle_index,       []).
:- http_handler(root(diagnostico), handle_diagnostico, []).
:- http_handler(root(sintomas),    handle_sintomas,    []).
:- http_handler(root(reportar),    handle_reportar,    []).
:- http_handler(root(reset),       handle_reset,       []).

handle_index(_Request) :-
   

handle_sintomas(_Request) :-
    findall(S, sintoma(S), Lista),
    reply_json_dict(_{sintomas: Lista}).

handle_diagnostico(_Request) :-
   
    reply_json_dict(_{diagnostico: Resultado}).

handle_reportar(Request) :-
  
handle_reset(_Request) :-
    reiniciar_sesion,
    reply_json_dict(_{ok: true, mensaje: "sesión reiniciada"}).