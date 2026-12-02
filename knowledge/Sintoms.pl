:- module(sintomas, [sintoma/1, falla_por_sintoma/2]).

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

:- dynamic sintoma_reportado/2.