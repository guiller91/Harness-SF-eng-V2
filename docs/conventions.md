# Convenciones

> Reglas vinculantes para todos los implementers. El `reviewer` valida contra esto.

## Naming

- **Objetos custom:** `PascalCase__c` (ej. `Territory__c`).
- **Campos custom:** `PascalCase__c`, descriptivos; sufijo de tipo cuando ayude
  (`__c`, relaciones `__r`).
- **Clases Apex:** `PascalCase`. Sufijos por rol:
  `XxxTriggerHandler`, `XxxService`, `XxxSelector`, `XxxController`, `XxxTest`.
- **LWC:** `camelCase` para la carpeta/componente; un componente por carpeta.
- **Flows:** `Objeto_Proposito` (ej. `Account_Territory_Assignment`).
- **Permission sets:** `PS_Area_Rol` (ej. `PS_Sales_TerritoryAdmin`).

## Patrón Trigger Handler (Kevin O'Hara style)

- **Un solo trigger por objeto.** El trigger no contiene lógica: instancia y
  delega en su handler.
- El handler extiende una clase base (`TriggerHandler`) y sobreescribe los
  contextos necesarios (`beforeInsert`, `afterUpdate`, ...).
- Control de recursión y bypass en la clase base, no disperso.

```apex
trigger AccountTrigger on Account (before insert, before update,
                                   after insert, after update) {
    new AccountTriggerHandler().run();
}
```

## Capas

- **Selector:** *toda* query SOQL/SOSL vive aquí (`XxxSelector`). Nadie más hace
  queries directas. Facilita FLS centralizado y reuso.
- **Service:** lógica de negocio, orquestación, transacciones. Sin SOQL directo
  (usa el selector). Sin lógica de UI.
- **Controller (LWC):** fino. `@AuraEnabled` que delega en service. Sin lógica
  de negocio pesada.

## Bulkificación

- Nada de SOQL/DML en bucles. Query fuera del loop, acumula en `List`/`Map`,
  DML una vez.
- Asume siempre lotes de hasta 200 (o más en batch). Tests con ≥200 registros.

## Tests

- **`TestDataFactory`** centraliza la creación de datos. Nunca `SeeAllData=true`.
- Aserciones de comportamiento con `Assert` (API moderna), no `System.assert`.
- Cubrir: caso feliz, bulk, negativo/error, límites.
- Cobertura objetivo: **≥85% por clase**.

## Seguridad (resumen; detalle en CHECKPOINTS.md)

- `with sharing` por defecto.
- CRUD/FLS antes de leer/escribir (`WITH USER_MODE` / `stripInaccessible`).
  VERIFICAR el patrón vigente contra la doc antes de fijarlo en una clase base.
- Bind variables en SOQL; nunca concatenar input.
- Acceso por permission set, mínimo necesario.
