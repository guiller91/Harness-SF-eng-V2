# CHECKPOINTS.md — Criterios de "done" (Salesforce)

Una feature **no está `done`** hasta que **todos** estos checkpoints estén en verde
**con el output real de los comandos adjunto** (sin truncar) en `progress/`.
"Debería pasar" no cuenta. Lo verifica `reviewer` + `security-reviewer`.

## 1. Calidad de código (Apex / LWC)

- [ ] **Code Analyzer sin violaciones** por encima del umbral de severidad
      configurado (`scripts/analyze.sh`). Apex, LWC y Flows incluidos.
- [ ] **`with sharing` por defecto** en clases que ejecutan en contexto de usuario.
      `without sharing` solo con justificación explícita en la spec.
- [ ] **Sin SOQL/SOSL/DML dentro de bucles.** Todo bulkificado: queries fuera del
      loop, colecciones para el DML.
- [ ] **SOQL sin concatenar input de usuario.** Bind variables (`:var`) siempre;
      si hay dinámico inevitable, `String.escapeSingleQuotes()` y justificación.
- [ ] **Patrón trigger handler** (un trigger por objeto que delega en una clase
      handler). Nada de lógica en el cuerpo del trigger.
- [ ] **Capas respetadas:** lógica de negocio en service, queries en selector
      (ver `docs/conventions.md`).
- [ ] **Nombres de API y metadata correctos** (objetos, campos `__c`, clases,
      Flows) y consistentes con `docs/conventions.md`.

## 2. Tests

- [ ] **Cobertura ≥ 85% POR CLASE** (no solo org-wide). Toda clase tocada en la
      feature cumple individualmente. El mínimo de producción es 75%; aquí el
      gate es 85% por clase.
- [ ] **Aserciones reales** (`Assert.areEqual(...)`), no solo "ejecutar para
      cubrir líneas". Se testea comportamiento, no líneas.
- [ ] **`TestDataFactory`** para los datos de prueba. **Nunca `SeeAllData=true`.**
- [ ] **Casos bulk** (≥200 registros) y casos negativos / de error cubiertos.
- [ ] **Jest** para cada LWC tocado, con mocks de Apex wire/imperative.

## 3. Seguridad (lo revisa `security-reviewer`)

- [ ] **CRUD/FLS comprobados** antes de leer/escribir: `WITH USER_MODE` /
      `Security.stripInaccessible` / `Schema...isAccessible()/isCreateable()/
      isUpdateable()` según el caso. Verificar el patrón vigente contra la doc.
- [ ] **Sharing correcto** según el caso de negocio (`with`/`without`/`inherited`).
- [ ] **Sin exposición de datos sensibles en LWC** (nada de devolver campos que el
      usuario no debería ver; respetar FLS también en lo que viaja al cliente).
- [ ] **Permission sets** definidos y mínimos (no perfiles ad-hoc, no permisos de
      más). El acceso a objetos/campos/Apex se concede por permission set.

## 4. Deploy

- [ ] **`sf project deploy validate` en verde** contra la org objetivo
      (`scripts/validate.sh`). Validación, no deploy real, salvo paso final.
- [ ] **Sin componentes huérfanos** ni referencias rotas en el manifest.
- [ ] El `scope.files` de la feature coincide con lo que realmente cambió.

## 5. Documentación

- [ ] `progress/history.md` actualizado con la feature y el output de verificación.
- [ ] `docs/architecture.md` actualizado si cambió el modelo de datos o decisiones
      de arquitectura.
- [ ] La spec en `docs/specs/<id>.md` refleja lo que se construyó (no solo lo
      planeado).

---

### Cómo se adjunta la evidencia

Cada review escribe en `progress/history.md` (o un anexo enlazado) el **comando
exacto ejecutado y su salida completa**. Si un comando no se pudo ejecutar, se dice
explícitamente por qué — no se marca el checkbox "por fe".
