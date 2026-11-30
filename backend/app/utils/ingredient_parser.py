import re

# Common units used in recipes
UNITS = [
    "kg",
    "g",
    "mg",
    "l",
    "ml",
    "cup",
    "cups",
    "tbsp",
    "tsp",
    "tablespoon",
    "tablespoons",
    "teaspoon",
    "teaspoons",
    "piece",
    "pieces",
    "pcs",
    "clove",
    "cloves",
    "slice",
    "slices",
    "pinch",
    "gram",
    "grams",
    "kilogram",
    "kilograms",
    "litre",
    "litres",
    "liter",
    "liters",
]

# Sort by length so "tablespoons" is checked before "tbsp", etc.
UNITS.sort(key=len, reverse=True)

UNIT_PATTERN = "|".join(re.escape(unit) for unit in UNITS)


def parse_ingredient_text(text: str) -> list[dict]:
    """
    Convert ingredient text into structured ingredients.

    Example:
    "2 eggs, 200g flour, 1 cup milk"

    Returns:
    [
        {"name": "eggs", "quantity": "2"},
        {"name": "flour", "quantity": "200 g"},
        {"name": "milk", "quantity": "1 cup"}
    ]
    """

    ingredients = []

    # Split the text into individual ingredients using commas
    # items = text.split(",")
    items = re.split(r"[,;\n]+", text)

    for item in items:

        item = item.strip()

        if not item:
            continue

        # Special case: "salt to taste"
        if "to taste" in item.lower():
            name = re.sub(r"\bto taste\b", "", item, flags=re.IGNORECASE).strip()

            ingredients.append({"name": name, "quantity": "to taste"})

            continue

        # Special case: "a pinch of pepper"
        match = re.match(r"^a pinch of (.+)$", item, flags=re.IGNORECASE)

        if match:
            name = match.group(1).strip()
            ingredients.append({"name": name, "quantity": "a pinch"})
            continue
        # if item.lower().startswith("a pinch of "):
        # name = item[11:].strip()
        # ingredients.append({"name": name, "quantity": "a pinch"})
        # continue

        # Pattern for quantities:
        # 2
        # 1/2
        # 1.5
        # 200
        # quantity_pattern = r"\d+(?:\.\d+)?|\d+/\d+"
        quantity_pattern = r"\d+\s+\d+/\d+|\d+/\d+|\d+(?:\.\d+)?"
        # Pattern for quantity + optional unit + ingredient name
        pattern = rf"""
            ^\s*
            (?P<quantity>{quantity_pattern})
            \s*
            (?P<unit>{UNIT_PATTERN})?
            \s*
            (?:of\s+)?
            (?P<name>.+)
            $
        """

        match = re.match(pattern, item, flags=re.IGNORECASE | re.VERBOSE)

        if match:

            quantity = match.group("quantity")
            unit = match.group("unit")
            name = match.group("name").strip()

            # Combine quantity and unit
            if unit:
                quantity = f"{quantity} {unit}"

            ingredients.append({"name": name, "quantity": quantity})

        else:

            # If no quantity is recognized, treat the whole
            # text as an ingredient name
            ingredients.append({"name": item, "quantity": "unspecified"})

    return ingredients


""" # Test the function with a sample input
if __name__ == "__main__":

    text = "2 eggs, 200g flour, 1 cup milk, 1 tbsp sugar, salt to taste, 1/2 onion; a pinch of pepper"

    result = parse_ingredient_text(text)

    for ingredient in result:
        print(ingredient)
"""
