
:- begin_tests(diagnostico, [
    setup(interview:reiniciar_sesion),
    cleanup(interview:reiniciar_sesion)
]).
test(diagnostico_basico) :-
    reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    assertz(sintomas:sintoma_reportado(enciende_pero_no_da_video, si)),
    diagnostico(Cs),
    assertion(member(fuente_de_poder, Cs)),
    assertion(member(memoria_ram, Cs)).

%prioridad según que tan grave
test(ranking_prioriza_alta_sobre_baja) :-
    reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),   % activa fuente y cable
    diagnostico_ordenado(Causas),
    nth1(I1, Causas, fuente_de_poder),   % alta
    nth1(I2, Causas, cable_de_poder),    % baja
    assertion(I1 < I2),
    !.
%desempata por menor coste

test(ranking_desempata_por_coste) :-
    reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),                 % fuente
    assertz(sintomas:sintoma_reportado(enciende_pero_no_da_video, si)),   % disco
    diagnostico_ordenado(Causas),
    nth1(I1, Causas, disco_duro),        % alta, 150
    nth1(I2, Causas, fuente_de_poder),   % alta, 200
    assertion(I1 < I2),
    !.

test(reparacion_existe_para_cada_causa) :-
    interview:reiniciar_sesion,
    forall(causa(C, _, _), reparacion(C, _)),
    !.
test(explicar_tiene_soporte) :-
    interview:reiniciar_sesion,
    forall(member(S, [no_enciende, no_gira_ventilador, no_hay_luz_encendida]),
    assertz(sintomas:sintoma_reportado(S, si))),
    findall(S, (falla_por_sintoma(S, fuente_de_poder), sintomas:sintoma_reportado(S, si)), Soporte),
    assertion(length(Soporte, 3)),
    !.

test(por_que_no_ausente_del_diagnostico) :-
    interview:reiniciar_sesion,
    diagnostico_interactivo(Causas),
    assertion(\+ member(cable_de_poder, Causas)),
    !.

test(por_que_no_detecta_ausente) :-
    interview:reiniciar_sesion,
    findall(S, (falla_por_sintoma(S, fuente_de_poder), \+ sintomas:sintoma_reportado(S, si)), Ausentes),
    assertion(member(olor_a_quemado, Ausentes)),
    !.

test(meta_interprete_produce_arbol) :-
    interview:reiniciar_sesion,
    probar(sospecha(fuente_de_poder), Arbol),
    Arbol = probado(sospecha(fuente_de_poder), _, _),
    !.

test(meta_interprete_falla) :-
    interview:reiniciar_sesion,
    probar(falla(fuente_de_poder), probado(falla(fuente_de_poder), _, _)),
    !.

test(tres_valores_si_reporta) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    assertion(sintoma_confirmado(no_enciende)),
    assertion(\+ sintoma_descartado(no_enciende)),
    !.

test(tres_valores_desconocido) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, desconocido)),
    assertion(sintoma_desconocido(no_enciende)),
    assertion(\+ sintoma_confirmado(no_enciende)),
    assertion(\+ sintoma_descartado(no_enciende)),
    !.

test(diagnostico_interactivo_usa_solo_si) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    assertz(sintomas:sintoma_reportado(no_gira_ventilador, desconocido)),
    diagnostico_interactivo(Causas),
    assertion(member(fuente_de_poder, Causas)),
    !.

test(reiniciar_sesion_limpia) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    reiniciar_sesion,
    assertion(\+ sintomas:sintoma_reportado(_, _)),
    !.

test(combinar_mitad_mitad) :-
    interview:reiniciar_sesion,
    combinar(0.5, 0.5, C),
    assertion(abs(C - 0.75) < 1.0e-9),
    !.

test(certeza_una_regla_dispara) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    assertz(sintomas:sintoma_reportado(no_gira_ventilador, si)),
    assertz(sintomas:sintoma_reportado(no_hay_luz_encendida, si)),
    certeza_de(fuente_de_poder, F),
    assertion(abs(F - 0.90) < 1.0e-9),
    !.

test(certeza_dos_reglas_combinan) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    assertz(sintomas:sintoma_reportado(no_gira_ventilador, si)),
    assertz(sintomas:sintoma_reportado(no_hay_luz_encendida, si)),
    assertz(sintomas:sintoma_reportado(olor_a_quemado, si)),
    certeza_de(fuente_de_poder, F),
    % 0.90 + 0.80*(1-0.90) = 0.98
    assertion(abs(F - 0.98) < 1.0e-9),
    !.

test(certeza_sin_evidencia_es_cero) :-
    interview:reiniciar_sesion,
    certeza_de(fuente_de_poder, F),
    assertion(F =:= 0.0),
    !.

test(diagnostico_con_certeza_ordenado) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(enciende_pero_no_da_video, si)),
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    diagnostico_con_certeza(Pares),
    nth1(I1, Pares, memoria_ram-_),     % 0.70
    nth1(I2, Pares, disco_duro-_),      % 0.65
    nth1(I3, Pares, cable_de_poder-_),  % 0.40
    assertion(I1 < I2),
    assertion(I2 < I3),
    !.

test(explicar_con_certeza_incluye_factor) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    assertz(sintomas:sintoma_reportado(no_gira_ventilador, si)),
    assertz(sintomas:sintoma_reportado(no_hay_luz_encendida, si)),
    with_output_to(string(Out), explicar_con_certeza(fuente_de_poder)),
    assertion(sub_string(Out, _, _, _, "0.90")),
    !.

test(guardar_y_cargar_sesion) :-
    
    tmp_file(sesion_test, Archivo),
    setup_call_cleanup(
        true,
        ( assertz(sintomas:sintoma_reportado(no_enciende, si)),
          assertz(sintomas:sintoma_reportado(no_gira_ventilador, no)),
          guardar_sesion(Archivo),
          reiniciar_sesion,
          assertion(\+ sintomas:sintoma_reportado(_, _)),
          cargar_sesion(Archivo),
          assertion(sintomas:sintoma_reportado(no_enciende, si)),
          assertion(sintomas:sintoma_reportado(no_gira_ventilador, no))
        ),
        catch(delete_file(Archivo), _, true)
    ),
    !.
%para el nlp
    test(parsear_oracion_simple) :-
        parsear_oracion('la computadora no prende', Sintomas),
        assertion(Sintomas == [no_enciende]),
        !.
    
    test(parsear_oracion_compuesta) :-
        parsear_oracion('la laptop no prende y el ventilador no gira', Sintomas),
        assertion(member(no_enciende, Sintomas)),
        assertion(member(no_gira_ventilador, Sintomas)),
        !.
    
    test(parsear_oracion_ignora_conectores) :-
        parsear_oracion('enciende pero no da video', Sintomas),
        assertion(Sintomas == [enciende_pero_no_da_video]),
        !.
    
    test(reportar_desde_texto_integra_con_sesion) :-
        reportar_desde_texto('no hay luz y hay olor a quemado'),
        assertion(sintomas:sintoma_reportado(no_hay_luz_encendida, si)),
        assertion(sintomas:sintoma_reportado(olor_a_quemado, si)),
        !.
%el arbol
    test(arbol_sld_muestra_exitos_y_fallos) :-
        reiniciar_sesion,
        assertz(sintomas:sintoma_reportado(enciende_pero_no_da_video, si)),
        with_output_to(string(Salida), arbol_sld(sospecha_activa(_))),
        assertion(sub_string(Salida, _, _, _, "memoria_ram")),
        assertion(sub_string(Salida, _, _, _, "fail")),
        !.
    test(razonamiento_narra_exitos_y_fallos) :-
        reiniciar_sesion,
        assertz(sintomas:sintoma_reportado(enciende_pero_no_da_video, si)),
        with_output_to(string(S), razonamiento),
        assertion(sub_string(S, _, _, _, "Éxito")),
        assertion(sub_string(S, _, _, _, "Falla")),
        assertion(sub_string(S, _, _, _, "memoria ram")),
        !.


%contrafactual

test(contrafactual_quita_causa) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    assertz(sintomas:sintoma_reportado(no_gira_ventilador, si)),
    assertz(sintomas:sintoma_reportado(no_hay_luz_encendida, si)),
    y_si(no_gira_ventilador, no, Delta),
    assertion(member(desaparece(fuente_de_poder-_), Delta)),
    !.

test(contrafactual_agrega_causa) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(enciende_pero_no_da_video, si)),
    y_si(no_enciende, si, Delta),
    assertion(member(aparece(cable_de_poder-_), Delta)),
    !.

test(contrafactual_sin_cambio) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    y_si(no_enciende, si, Delta),
    assertion(\+ member(desaparece(_, _), Delta)),
    assertion(\+ member(aparece(_, _), Delta)),
    !.

test(contrafactual_restaura_estado) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    y_si(no_enciende, no, _),
    assertion(sintomas:sintoma_reportado(no_enciende, si)),
    !.

test(contrafactual_sintoma_ausente) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    y_si(no_gira_ventilador, si, _),
    assertion(\+ sintomas:sintoma_reportado(no_gira_ventilador, _)),
    !.
%razonamiento inverso (que_necesito_para)
test(necesito_para_faltante) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    assertz(sintomas:sintoma_reportado(no_gira_ventilador, si)),
    que_necesito_para(fuente_de_poder, Cambios),
    assertion(member(cambio(no_hay_luz_encendida, _, si), Cambios)),
    !.

test(necesito_para_ya_activada) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    assertz(sintomas:sintoma_reportado(no_gira_ventilador, si)),
    assertz(sintomas:sintoma_reportado(no_hay_luz_encendida, si)),
    que_necesito_para(fuente_de_poder, Cambios),
    assertion(Cambios == []),
    !.

test(necesito_para_sintoma_ausente) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    que_necesito_para(fuente_de_poder, Cambios),
    assertion(member(cambio(no_gira_ventilador, no_reportado, si), Cambios)),
    !.

test(necesito_para_restaura_estado) :-
    interview:reiniciar_sesion,
    assertz(sintomas:sintoma_reportado(no_enciende, si)),
    que_necesito_para(fuente_de_poder, _),
    assertion(sintomas:sintoma_reportado(no_enciende, si)),
    assertion(\+ sintomas:sintoma_reportado(no_gira_ventilador, _)),
    !.

:- end_tests(diagnostico).
