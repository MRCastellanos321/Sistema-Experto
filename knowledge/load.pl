prolog
:- use_module('knowledge/hardware').
:- use_module('knowledge/sintomas').

% diagnostico basico incio
diagnostico(Causas) :-
    findall(C, (sintoma(S), falla_por_sintoma(S, C)), Cs),
    sort(Cs, Causas).