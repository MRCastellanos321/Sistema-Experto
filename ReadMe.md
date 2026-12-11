## 1. Resumen Introductorio

El proyecto implementa un sistema experto de diagnóstico de fallas de hardware en una PC, usando Prolog como motor de razonamiento y base de conocimiento. A partir de síntomas reportados por el usuario, el sistema infiere una lista priorizada de causas posibles, con un factor de confianza numérico calculado mediante un modelo simplificado del sistema experto MYCIN.

Además del diagnóstico, el sistema puede:

- Explicar su razonamiento (por qué cree algo, por qué descarta otra cosa, y con qué confianza)

- Responder preguntas hipotéticas como "¿y si el ventilador sí girara?" (razonamiento contrafactual)

- Sugerir qué evidencia adicional sería más informativa

- Responder la pregunta inversa: "¿qué síntomas necesito para diagnosticar X?" (razonamiento inverso)

- Guiar la reparación de la causa más probable

## 2. Requisitos e instalación

**Requisitos:**

- SWI-Prolog 9.0 o superior (`swipl --version`).

- Opcional: `curl` y `jq` para probar la API web.

**Instalación:**

```bash
git clone [URL]
cd Sistema-Experto
```

**Verificación:**

```bash
swipl -g "use_module(load), halt"
```

Debe imprimir `true.` sin warnings.

**Cargar el sistema:**

```bash
swipl load.pl
```

O también se puede en la raíz del proyecto:

```bash
make web
```

Al hacerlo aparece la bienvenida con los síntomas, causas y comandos disponibles.

**Correr los tests:**

```prolog
?- consult('test/test_diagnostico.pl').
?- run_tests.
```

**Correr la demo completa, 15 bloques, todo el sistema:**

```prolog
?- consult('demo.pl').
?- demo.
```
## 3. Arquitectura del sistema

El proyecto está organizado en módulos Prolog con dependencias unidireccionales, con `load` como orquestador, y un modulo de ayuda, `nlp` para parsing y `web` independientes por la naturaleza de sus funciones.

**Regla de dependencia:** cada módulo importa solo hacia abajo. `load` conoce todo, `interview` no sabe que `load` existe. Esto evita ciclos.

**Módulos:**

| Módulo | y su responsabilidad |
|---|---|
| knowledge/hardware.pl | : Causas, severidades, costes, pasos de reparación |
| knowledge/Sintoms.pl | : Síntomas, reglas con certeza, base dinámica de reportes |
| interview.pl | : Entrevista interactiva, lógica de tres valores, persistencia |
| certeza.pl | : Modelo MYCIN, combinación de reglas, ranking con confianza |
| explain.pl | : Explicaciones, meta-intérprete SLD, árbol de prueba |
| contrafactual.pl | : Razonamiento "¿y si..." |
| inverso.pl | : Razonamiento inverso "¿qué necesito para..." |
| nlp.pl | : Parser DCG de lenguaje natural |
| ayuda.pl | : Bienvenida y sistema de ayuda |
| web.pl | : API HTTP + JSON (opcional) |
| load.pl | : Orquestador: imports + predicados de conveniencia |
| test/test_diagnostico.pl | : 35 pruebas para demostrar que funciona |
| demo.pl | : Demostración completa del sistema |

## 4. Explicación de las funciones de cada parte del códigp

#### 4.1 Síntomas

El sistema reconoce 5 síntomas:

| nombre de atómo en código y | su versión legible listados |
|---|---|
| no_enciende: | La computadora no enciende / no arranca |
| no_gira_ventilador: | El ventilador no gira |
| no_hay_luz_encendida: | No se enciende ningún led |
| enciende_pero_no_da_video: | Enciende pero no muestra imagen |
| olor_a_quemado: | Se percibe olor a quemado |

Los nombres internos son los que el usuario debe escribir en los comandos, la forma legible se muestra en la bienvenida y en la ayuda.

#### 4.2 Causas

Cuatro causas posibles, cada una con severidad y coste estimado:

| Causa | /Severidad | /Coste |
|---|---|---|
| fuente_de_poder | alta | 200 |
| disco_duro | alta | 150 |
| memoria_ram | media | 80 |
| cable_de_poder | baja | 20 |

#### 4.3 Reglas con certeza (modelo MYCIN)

Cada regla es de la forma `regla(Causa, [SíntomasRequeridos], Confianza)`:

```prolog
regla(fuente_de_poder, [no_enciende, no_gira_ventilador, no_hay_luz_encendida], 0.90).
regla(fuente_de_poder, [olor_a_quemado], 0.80).
regla(cable_de_poder,  [no_enciende], 0.40).
regla(memoria_ram,     [enciende_pero_no_da_video], 0.70).
regla(disco_duro,      [enciende_pero_no_da_video], 0.65).
```

Una regla dispara solo si todos sus síntomas requeridos están en estado "si". Si varias reglas de la misma causa disparan, sus confianzas se combinan con la fórmula MYCIN:

> C = C₁ + C₂ · (1 − C₁)

Esto refleja que dos evidencias independientes refuerzan la hipótesis sin sumar linealmente (dos evidencias de 0.5 dan 0.75, no 1.0).

#### 4.4 Reparaciones

Cada causa tiene asociada una lista de pasos de reparación. Se muestran al pedir `diagnostico_con_reparacion`

## 5. Cómo se usa el sistema

#### 5.1 Inicio

```bash
swipl load.pl
```

Al cargar, el sistema muestra la bienvenida con:

- Los 5 síntomas disponibles (átomo interno + descripción legible)

- Las 4 causas que diagnostica, con severidad y coste

- Los valores válidos: si | no | desconocido

- Los comandos principales

**Comandos de referencia rápida:**

```prolog
% Reportar
entrevistar(_).
reportar_desde_texto("la computadora no prende").
reportar_sintoma(no_enciende, si).

% Diagnóstico
mostrar_ranking_certeza.
mostrar_ranking.
diagnostico_con_certeza(P).

% Explicaciones
explicar(Causa).
explicar_por_que_no(Causa).
explicar_con_certeza(Causa).
razonamiento.
arbol_de(Goal).

% Contrafactual
y_si(Sintoma, Valor).
y_si(Sintoma, Valor, Delta).
sugerencias_contrafactual.

% Inverso
que_necesito_para(Causa, Cambios).
mostrar_que_necesito_para(Causa).
sugerencias_inverso.

% Reparación
guiar_reparacion(Causa).
diagnostico_con_reparacion.

% Persistencia
guardar_sesion.
cargar_sesion.
reiniciar_sesion.

% Ayuda
ayuda.
ayuda(Tema).
```

#### 5.2 Reportar síntomas

Hay tres formas implementadas para elegir:

- Entrevista guiada, o sea que el sistema pregunta uno por uno:

```prolog
?- entrevistar(_).
¿no_enciende? (s = sí / n = no / ? = no sé): si
¿no_gira_ventilador? (s = sí / n = no / ? = no sé): si
¿no_hay_luz_encendida? (s = sí / n = no / ? = no sé): no
¿enciende_pero_no_da_video? (s = sí / n = no / ? = no sé): no
¿olor_a_quemado? (s = sí / n = no / ? = no sé): si
true.
```

La entrevista acepta variantes: `s`, `S`, `si`, `sí`, `Si`, `Sí` para "sí"; `n`, `N`, `no`, `No` para "no"; `?`, `x` para "no sé", y no requiere punto final

- Lenguaje natural con una sola frase:

```prolog
?- reportar_desde_texto("la computadora no prende y el ventilador no gira").
Reportados desde texto: [no_enciende, no_gira_ventilador]
```

El parser DCG normaliza tildes y minúsculas antes de tokenizar, así que `"la máquina no prende"` y `"LA MAQUINA NO PRENDE"` dan el mismo resultado.

- Síntoma por síntoma:

```prolog
?- reportar_sintoma(no_enciende, si).
?- reportar_sintoma(olor_a_quemado, si).
```

`reportar_sintoma/2` acepta átomos (`no_enciende`), strings con guiones (`"no_enciende"`), strings con espacios (`"no enciende"`), o lenguaje natural (`"la máquina no prende"`). Valida que el síntoma exista (en `sintoma/1` o en `regla/3`).

Los tres métodos pueden combinarse en la misma sesión, el estado se acumula en la base dinámica `sintomas:sintoma_reportado/2`.

#### 5.3 Consultar el diagnóstico

```prolog
?- mostrar_ranking_certeza.
=== Diagnóstico con certeza (MYCIN) ===

1. fuente_de_poder  [confianza: 80%, severidad: alta, coste estimado: 200]
2. cable_de_poder   [confianza: 40%, severidad: baja, coste estimado: 20]
```

Cada causa lleva su confianza numérica (en porcentaje, redondeada) y sus datos de severidad y coste estimado.

Alternativa por severidad (sin confianza):

```prolog
?- mostrar_ranking.
=== Diagnóstico ordenado por severidad ===

1. disco_duro  [severidad: alta, coste estimado: 150]
2. fuente_de_poder  [severidad: alta, coste estimado: 200]
3. memoria_ram  [severidad: media, coste estimado: 80]
4. cable_de_poder  [severidad: baja, coste estimado: 20]
```

El desempate por severidad es: mayor severidad primero, luego menor coste.

#### 5.4 Pedir explicaciones

```prolog
?- explicar(fuente_de_poder).
[?] ¿Por qué fuente_de_poder?
    Porque se observan los síntomas:
      - no_enciende
      - no_gira_ventilador
      - olor_a_quemado

?- explicar_por_que_no(memoria_ram).
[?] memoria_ram no esta activa: ninguno de sus sintomas requeridos fue confirmado.
    Para activarla necesitarias confirmar: [enciende_pero_no_da_video]

?- explicar_con_certeza(fuente_de_poder).
[?] ¿Por qué fuente_de_poder? (certeza: 0.80)
    * confianza 0.80 vía [olor_a_quemado]

?- razonamiento.
=== Cómo razonó el sistema ===
Tengo 5 reglas. Las pruebo en orden, una por una.
```

`razonamiento/0` imprime una narrativa paso a paso del proceso de inferencia, regla por regla. `arbol_de(Goal)` muestra el árbol de prueba SLD simplificado para un goal cualquiera.

#### 5.5 Razonamiento contrafactual ("¿y si...?")

```prolog
?- y_si(no_gira_ventilador, no).
[?] ¿Y si no_gira_ventilador fuera "no"?
   (Actualmente está en "si")
   Sin cambios: el diagnóstico no depende de ese síntoma

?- y_si(olor_a_quemado, no).
[?] ¿Y si olor_a_quemado fuera "no"?
   (Actualmente está en "si")
   - fuente_de_poder DESAPARECE COMO POSIBILIDAD (antes 0.80)

   Conclusión:
   - Hipótesis de posible problema descartadas: [fuente_de_poder]
```

El sistema:

1. Guarda el estado actual

2. Aplica la hipótesis contrafactual

3. Recalcula el diagnóstico

4. Restaura el estado original (incluso si algo falla, gracias a `setup_call_cleanup/3`)

5. Reporta el delta: qué causas aparecen, desaparecen, cambian o se mantienen

**Sugerencias de qué contrafactual vale más la pena:**

```prolog
?- sugerencias_contrafactual.
[?] Los cambios más informativos serían:

  1. olor_a_quemado = desconocido    -> variacion de certeza: 0.80
  2. olor_a_quemado = no             -> variacion de certeza: 0.80
  3. no_enciende = desconocido       -> variacion de certeza: 0.40

Prueba: ?- y_si(olor_a_quemado, desconocido).
```

El sistema enumera los cambios posibles, calcula la variación de certeza total (eso es cuánto cambió de su valor anterior)que produciría cada uno, y ordena por magnitud.

#### 5.6 Razonamiento inverso ("¿qué necesito para...?")

```prolog
?- mostrar_que_necesito_para(memoria_ram).
[?] ¿Qué necesitas para diagnosticar "memoria_ram"?

   actualmente reportaste:
     - no_enciende = si
     - no_gira_ventilador = si
     - olor_a_quemado = si

   Cambios mínimos necesarios (1):
     1. enciende_pero_no_da_video: no_reportado -> si

   Certeza resultante: 0.70
```

Si la causa ya está activa (certeza ≥ 0.5), el sistema lo detecta:

```prolog
?- mostrar_que_necesito_para(fuente_de_poder).
[?] ¿Qué necesitas para diagnosticar "fuente_de_poder"?
   Ya esta activa: no requiere cambios.
   Certeza actual: 0.80
```

Para ver todas las causas activables con un solo cambio:

```prolog
?- sugerencias_inverso.
[?] Causas activables con un solo cambio:

  - disco_duro  <- enciende_pero_no_da_video: no_reportado -> si
  - memoria_ram  <- enciende_pero_no_da_video: no_reportado -> si
```

#### 5.7 Reparación

```prolog
?- diagnostico_con_reparacion.
Causa más prioritaria: fuente_de_poder

=== Reparación para fuente_de_poder ===
  * Apaga y desconecta el equipo
```

#### 5.8 Persistencia

```prolog
?- guardar_sesion.        % escribe sesion.pl
?- reiniciar_sesion.      % limpia la base dinámica
?- cargar_sesion.         % recarga desde sesion.pl
```

#### 5.9 Ayuda

```prolog
?- ayuda.                          % índice de temas
?- ayuda(entrada).                 % cómo reportar síntomas
?- ayuda(diagnostico).             % cómo ver el diagnóstico
?- ayuda(explicacion).             % explicaciones
?- ayuda(inverso).                 % razonamiento inverso
?- ayuda(persistencia).            % guardar/cargar
```

## 6. Demostración rápida ya preparada:

Para una demostración completa en una sola línea:

```prolog
?- consult('demo.pl').
?- demo.
```

El predicado `demo/0` recorre 15 bloques y cada uno muestra/testea estas secciones en orden:

1. Reset

2. Base de conocimiento (causas, síntomas, reglas)

3. Parser NLP

4. Reportar síntomas (3 formas)

5. Lógica de tres valores

6. Diagnóstico con certeza

7. Explicaciones (por qué sí / por qué no / con certeza)

8. Razonamiento narrativo

9. Meta-intérprete (árbol SLD)

10. Contrafactual (3 tipos de cambio)

11. Razonamiento inverso

12. Reparación

13. Persistencia

14. Ayuda

15. Reset final

Es la forma más rápida de ver todo lo implementado con funcionamiento en una sola invocación

## 7. Pruebas

El proyecto incluye 35 pruebas, y cada módulo tiene al menos una prueba que verifica que todo esté bien

**Ejecución:**

```bash
swipl -g "consult('load.pl'), consult('test/test_diagnostico.pl'), run_tests, halt"
```

**Cobertura aproximada por módulo:**

| Módulo | Tests |
|---|---|
| diagnostico/1 + ranking | 4 |
| explain.pl (meta-intérprete) | 7 |
| interview.pl (3 valores) | 4 |
| certeza.pl (MYCIN) | 6 |
| contrafactual.pl | 5 |
| inverso.pl | 4 |
| interview.pl (persistencia) | 1 |
| NLP | 4 |
| **Total** | **35** |

## 8. Resolución de problemas

**Síntoma: `Unknown procedure: reiniciar_sesion/0`**

El test file se está cargando antes que `load.pl`. Orden correcto:

```bash
swipl load.pl
?- consult('test/test_diagnostico.pl').
?- run_tests.
```

**Síntoma: warnings `Unknown procedure` al cargar demo.pl**

Falta `load.pl`, `demo.pl` no es módulo y se carga en `user`, pero los predicados que usa vienen de módulos que `load.pl` importa, así que si se carga `demo.pl` sin `load.pl`, todos los predicados son `Unknown procedure`, por eso viene primero: `swipl load.pl` primero.

**Síntoma: el parser nlp no reconoce una frase**

El DCG tiene un vocabulario cerrado limitado, frases fuera de las variantes definidas devuelven `false`

**Síntoma: `diagnostico_con_certeza/1` devuelve `[]`**

Ningún síntoma está reportado, lo que significa que hay que `reportar_sintoma/2` o `reportar_desde_texto/1` primero.

**Síntoma: `y_si/2` devuelve `false`**

El valor tiene que ser uno de `si | no | desconocido`, `y_si/3` valida con `memberchk/2`

## 9. Conceptos aprendidos cubiertos por el proyecto

Concepto y dónde se aplica:

| Concepto | Dónde se aplica |
|---|---|
| Hechos y reglas | hardware.pl, en Sintoms.pl |
| Unificación y matching | member/2 en falla_por_sintoma/2 |
| Backtracking | findall/3, forall/2, búsqueda sobre reglas |
| Negación por fallo | \+ sintomas:sintoma_reportado/2 en certeza_de/2, explicar_por_que_no/1 |
| Recursión | mostrar_pares/2, take/3, todos_reportados/1, resolver/3 |
| Listas | findall/3, predsort/3, foldl/4, maplist/2 |
| Ordenamiento | predsort/3 en diagnostico_con_certeza/1 |
| Módulos | en todos los archivos, use_module/1, module/2 |
| Base dinámica | assertz/1, retractall/1 en interview.pl, contrafactual.pl |
| Meta-programación, | clause/2, call/1 en explain.pl (probar/2, arbol_sld/1) |
| DCG | nlp.pl (gramática de síntomas, parser) |
| Persistencia | setup_call_cleanup/3 + open/3 en guardar_sesion/1 |
| HTTP + JSON | web.pl (opcional) |
| setup_call_cleanup/3 | Restauración de estado en contrafactual.pl, persistencia, inverso.pl |
| Razonamiento | contrafactual donde un hecho nuevo retracta conclusiones |
| Factores de certeza (MYCIN) | combinar/3, certeza_de/2 |
| Razonamiento contrafactual | y_si/2, y_si/3 |
| Razonamiento inverso oen | que_necesito_para/2 |

## 10. Limitaciones y trabajo futuro

- Base de conocimiento pequeña con 5 síntomas y 4 causas, solo lo suficiente para mostrar el sistema

- NLP con vocabulario cerrado, que reconoce las variantes definidas en la DCG, una frase fuera del vocabulario falla y devuelve false, no error

- Certeza MYCIN simplificada, que no implementa el modelo completo con factores de credibilidad negativos ni explicaciones de plausibilidad

**Extensiones posibles:**

- Case-Based Reasoning (CBR): guardar [síntomas] => causa_correcta y diagnosticar por similitud cuando hay un caso parecido.

- Completar inverso completa: que_necesito_para/2 actual solo considera una causa objetivo, pero una versión completa podría considerar combinaciones de múltiples causas.

- Interfaz web pulida: la API HTTP actual devuelve JSON, una UI con formulario HTML, botones por síntoma y gráfico del árbol SLD mejoraría la accesibilidad.

- Aprendizaje de pesos: ajustar las confianzas de cada regla según retroalimentación del usuario (assertz/retract sobre regla/3)

## 11. Conclusiones

El proyecto cubre los temas centrales del curso de Programación Declarativa. Los 35 tests verifican el comportamiento de cada módulo de forma aislada, y demo.pl narra el sistema completo en una sola invocación. El sistema responde las cuatro preguntas de un experto humano:

- ¿Qué tiene la PC? => mostrar_ranking_certeza/0

- ¿Por qué? => explicar/1, explicar_con_certeza/1

- ¿Qué falta? => explicar_por_que_no/1

- ¿Y si...? => y_si/2

- ¿Qué necesito para...? => que_necesito_para/2