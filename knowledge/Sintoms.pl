:- module(sintomas, [
    sintoma/1,
    falla_por_sintoma/2,
    regla/3,
    sintoma_reportado/2
]).

sintoma(no_enciende).
sintoma(no_gira_ventilador).
sintoma(no_hay_luz_encendida).
sintoma(enciende_pero_no_da_video).
sintoma(olor_a_quemado).
% regla(Causa, [SintomasRequeridos], Confianza entre (0,1])  esto va a ser para que pueda decir q tan seguro esta de algo
% Confianza ∈ (0,1]. Una regla dispara solo si TODOS sus síntomas están 'si'.
regla(fuente_de_poder, [no_enciende, no_gira_ventilador, no_hay_luz_encendida], 0.90).
regla(fuente_de_poder, [olor_a_quemado],                                       0.80).
regla(cable_de_poder,  [no_enciende],                                          0.40).
regla(memoria_ram,     [enciende_pero_no_da_video],                            0.70).
regla(disco_duro,      [enciende_pero_no_da_video],                            0.65).

% Derivado:mantiene compatibilidad con explicar, diagnostico
falla_por_sintoma(S, C) :-
    regla(C, Sintomas, _),
    member(S, Sintomas).

:- dynamic sintoma_reportado/2.