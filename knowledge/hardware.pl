:- module(hardware, [causa/3, falla/1]).

% causa(nombre, costeEstimado, grave)
causa(fuente_de_poder, 200, alta).
causa(cable_de_poder, 20, baja).
causa(disco_duro, 150, alta).
causa(memoria_ram, 80, media).

% una causa es una falla potencial.
falla(Causa) :-
    causa(Causa, _, _).
