# Feed Me — Entity-Relationship Diagram

The diagram models profiles, a shared ingredient catalog, user-owned pantry records, recipes, recipe ingredients, and saved meals. `users.id` is the Supabase Auth UUID; every personal record points to that identity.

```mermaid
erDiagram
    AUTH_USERS ||--|| USERS : "auth identity"
    USERS ||--o{ PANTRY_ITEMS : owns
    INGREDIENTS ||--o{ PANTRY_ITEMS : appears_in
    USERS ||--o{ RECIPES : creates
    RECIPES ||--|{ RECIPE_INGREDIENTS : contains
    INGREDIENTS ||--o{ RECIPE_INGREDIENTS : used_by
    USERS ||--o{ SAVED_MEALS : saves
    RECIPES ||--o{ SAVED_MEALS : saved_as

    AUTH_USERS {
        uuid id PK
    }
    USERS {
        uuid id PK, FK
        text display_name
        timestamptz created_at
    }
    INGREDIENTS {
        uuid id PK
        text name UK
        text category
        timestamptz created_at
    }
    PANTRY_ITEMS {
        uuid id PK
        uuid user_id FK
        uuid ingredient_id FK
        numeric quantity
        text unit
        date expires_on
        timestamptz created_at
    }
    RECIPES {
        uuid id PK
        uuid user_id FK "nullable for shared seed recipes"
        text title
        text instructions
        integer prep_minutes
        integer servings
        boolean is_public
        timestamptz created_at
    }
    RECIPE_INGREDIENTS {
        uuid recipe_id PK, FK
        uuid ingredient_id PK, FK
        numeric quantity
        text unit
    }
    SAVED_MEALS {
        uuid user_id PK, FK
        uuid recipe_id PK, FK
        timestamptz saved_at
    }
```

## Normalization

- **1NF:** Each column stores one value; repeated ingredient lists are represented as separate rows rather than arrays or comma-separated values.
- **2NF:** `recipe_ingredients` uses `(recipe_id, ingredient_id)` as its composite primary key. Quantity and unit describe that full recipe/ingredient pairing; other tables have single-column keys.
- **3NF:** Ingredient names/categories live once in `ingredients`, while pantry and recipe link tables store their foreign keys. User profile details live in `users`; non-key attributes depend on their table's key, not on another non-key attribute.

The `users` profile is created only for an existing `auth.users` account. Recipes with `is_public = true` may be read publicly; user-created private recipes remain owner-only.
