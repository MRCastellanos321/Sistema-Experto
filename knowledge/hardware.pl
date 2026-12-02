:- module(hardware, [ causa/3, falla/1, reparacion/2, prioridad/2, severidad_de/2 ]).

% causa(nombre, costeEstimado, grave)
causa(fuente_de_poder, 200, alta).
causa(cable_de_poder, 20, baja).
causa(disco_duro, 150, alta).
causa(memoria_ram, 80, media).

% una causa es una falla potencial.
falla(Causa) :-
    causa(Causa, _, _).

prioridad(alta,  3).
prioridad(media, 2).
prioridad(baja,  1).

severidad_de(Causa, Prioridad) :-
    causa(Causa, _, Sev),
    prioridad(Sev, Prioridad).

reparacion(fuente_de_poder, [
    'Apaga y desconecta el equipo'
]).

reparacion(cable_de_poder, [
    'Verifica que el cable esté bien conectado en ambos extremos',
    'Prueba con otro cable',
    'Prueba en otro tomacorriente'
]).

reparacion(disco_duro, [
    'Escucha si del disco salen ruidos raros'
  
]).

reparacion(memoria_ram, [
    'Apaga y desconecta el equipo'
]).