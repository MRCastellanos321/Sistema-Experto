:- module(sintomas, [sintoma/1, 
    falla_por_sintoma/2, 
    sintoma_reportado/2]).

sintoma(no_enciende).
sintoma(no_gira_ventilador).
sintoma(no_hay_luz_encendida).
sintoma(enciende_pero_no_da_video).

falla_por_sintoma(no_enciende, cable_de_poder).
falla_por_sintoma(no_enciende, fuente_de_poder).
falla_por_sintoma(no_gira_ventilador, fuente_de_poder).
falla_por_sintoma(no_hay_luz_encendida, fuente_de_poder).
falla_por_sintoma(enciende_pero_no_da_video, memoria_ram).
falla_por_sintoma(enciende_pero_no_da_video, disco_duro).
falla_por_sintoma(olor_a_quemado, fuente_de_poder).

% regla(Causa, [SintomasRequeridos], Confianza entre (0,1])  esto va a ser para que pueda decir q tan seguro esta de algo
regla(fuente_de_poder, [no_enciende, no_gira_ventilador, no_hay_luz_encendido], 0.90).
regla(fuente_de_poder, [olor_a_quemado], 0.80).
regla(cable_de_poder,   [no_enciende], 0.40).
regla(memoria_ram,      [enciende_pero_no_da_video], 0.70).
regla(disco_duro,       [enciende_pero_no_da_video], 0.65).


:- dynamic sintoma_reportado/2.