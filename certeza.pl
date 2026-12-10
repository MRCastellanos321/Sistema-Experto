 :- module(certeza, [
        combinar/3,
        certeza_de/2,
        diagnostico_con_certeza/1,
        mostrar_ranking_certeza/0
    ]).
    
    :- use_module('knowledge/hardware.pl').
    :- use_module('knowledge/Sintoms.pl').
    
    %C = C1 + C2x(1 - C1)., asume C1, C2 pertenece a [0,1]
    combinar(C1, C2, C) :-
        C is C1 + C2 * (1 - C1).
    
    % certeza_de(+Causa, -Factor)
    %Factor = 0.0 si ninguna regla dispara
    %Factor pertenece a 0,1 combinando todas las que disparan
    certeza_de(Causa, Factor) :-
        findall(F, (regla(Causa, Sintomas, F),
                    forall(member(S, Sintomas), sintomas:sintoma_reportado(S, si))),
               Factores),
        (   Factores = [] -> Factor = 0.0
        ;   Factores = [F0|Fs] -> foldl(combinar, Fs, F0, Factor)
        ).
    
    % diagnostico_con_certeza-Pares)
    %pares Causa-Factor ordenado por Factor descendente, F > 0
    diagnostico_con_certeza(Pares) :-
        findall(C, regla(C, _, _), CsRaw),
        sort(CsRaw, Cs),
        findall(C-F, (member(C, Cs), certeza_de(C, F), F > 0), ParesRaw),
        predsort(por_factor_desc, ParesRaw, Pares).
    
    por_factor_desc(Orden, C1-F1, C2-F2) :-
        compare(O, F2, F1),                 % descendente por certeza
        (   O == (=) -> compare(Orden, C1, C2)   % empate por nombre
        ;   Orden = O ).  % invertir para descendente
    
    %presentacion
    mostrar_ranking_certeza :-
        diagnostico_con_certeza(Pares),
        format('~n=== Diagnóstico con certeza (MYCIN) ===~n~n'),
        mostrar_pares(Pares, 1).
    
    mostrar_pares([], _).
    mostrar_pares([C-F|Resto], N) :-
        causa(C, Coste, Sev),
        Porcentaje is round(F * 100),
        format('~w. ~w  [confianza: ~w%, severidad: ~w, coste estimado: ~w]~n',
              [N, C, Porcentaje, Sev, Coste]),
        N2 is N + 1,
        mostrar_pares(Resto, N2).