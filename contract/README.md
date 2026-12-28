# The API, written first

`parts/*.yaml` is what we write. `openapi.json` is the same thing in one file, made by the tool. The Dart client, the mock
server in the app and the later real server all follow it. Nothing here is a real person: every name, number and reading is made up.

```
contract/
  parts/common.yaml          shared shapes: Problem, GeoPoint, DateRange, IdempotencyKey
  parts/<area>.yaml          one area: its paths and its schemas
  fixtures/<area>/<operationId>.json          the sample answer of an operation
  fixtures/<area>/<operationId>.<case>.json   another sample of the same shape, for example `empty`
  openapi.json               made by the tool, committed, never edited by hand
```

After any change, in `app/`: `dart run tool/contract.dart`. It bundles the parts, checks every sample against its schema,
writes the mock's data and generates the client in `packages/emd_api`. With `--check` it only compares, for CI.

## Rules

1. **Data, not sentences.** Send `nextFreeAt: 2026-06-12T11:00:00Z`, never "Today, 4:30 PM". Send `status: out_for_delivery`, never
   "Out for delivery". The app has the words, in every language. Free text that a person wrote (a doctor's note, a message, a name) is data.
2. **Names.** Paths `/kebab-case/{camelCaseId}`, plural nouns. Fields and `operationId` in camelCase, `operationId` starts with a verb and is
   unique in the whole API. Schemas in PascalCase, unique in the whole API. Enum values in snake_case. One tag per operation: the area.
3. **Types.** Ids are strings. Money is an integer in paise and ends in `Paise`. A day is `format: date`. A moment is `format: date-time`,
   in UTC with `Z`. A share of something is 0 to 1. A unit is a separate field.
4. **Keep schemas plain.** `type`, `properties`, `required`, `items`, `enum`, `format`, `$ref`, `description`. No `allOf`, `oneOf`, `anyOf`, no
   inline objects or inline enums in a property: give each its own named schema. A field that may be missing is left out of `required`, never null.
5. **An enum is a promise.** The app stops on a value it does not know, so a new value is a new version of the API.
6. **Errors** are `Problem` (RFC 9457) with a `code` the app can switch on. List the codes in the description of the operation.
7. **A write answers with the thing it changed.** Then the app never has to guess. Something that costs money, sends an alarm or books a time
   takes an `Idempotency-Key`, so a retry never does it twice.
8. **Long lists** answer `{ items, next }` and take `cursor`. Short ones (under 100 for life) are a plain array.
9. **Health data says who, what and until when.** Every sharing, view and consent carries the recipient, the kinds of record, and an end.
10. **What stays on the phone is not in here:** readings, doses taken, how many are left, reminders, the answers of the morning brief. See `emd_core`.
    Two things leave it, each after its own consent and only as far as that goes: the one page for a doctor (`shareDoctorView`), and the
    day for somebody who looks after the person (`sendCareDay`).

The sample day is **Friday 12 June 2026, 1:05 PM in India** (`2026-06-12T07:35:00Z`). Every sample date is counted from there.

## Shape of a part

```yaml
paths:
  /doctors/{doctorId}:
    get:
      operationId: getDoctor
      tags: [doctors]
      summary: One doctor, as their page shows it
      parameters:
        - { name: doctorId, in: path, required: true, schema: { type: string } }
      responses:
        "200":
          description: The doctor
          content: { application/json: { schema: { $ref: "#/components/schemas/Doctor" } } }
        default: { $ref: "common.yaml#/components/responses/Problem" }
components:
  schemas:
    Doctor:
      type: object
      required: [id, name, videoFeePaise]
      properties:
        id: { type: string }
        name: { type: string }
        videoFeePaise: { type: integer }
```

A reference to another part is written `other.yaml#/components/schemas/Name`.
