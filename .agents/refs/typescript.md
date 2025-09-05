# TypeScript Quick Refs (v5.6)
- Lib .d.ts path: node_modules/typescript/lib/
- tsconfig.json: enable noUncheckedIndexedAccess, exactOptionalPropertyTypes
- Narrowing: use guards/predicates, avoid `as` unless justified
- Fix patterns:
  - "Possibly undefined" → guard or optional chaining
  - "Not assignable" → adjust generic constraints, don't cast blindly
