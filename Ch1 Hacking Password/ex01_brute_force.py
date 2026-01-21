import hashlib
import itertools


def generate_substitutions(word: str) -> set:
    """Generate all possible substitutions for a word.

    For each character in the input word, the possible substitutions are:
    - keep the original character (preserves case)
    - uppercase the character
    - if the character is 'o' (any case), also substitute with '0'
    - if the character is 'i' or 'l' (any case), also substitute with '1'

    Returns a set of unique substitution strings.
    Example: generate_substitutions('oil') -> {'oil', 'o1l', 'O1L', '0i1', ...}
    """
    if word == "":
        return {""}

    options = []
    for ch in word:
        ch_opts = {ch, ch.upper()}  # keep original (same case) and uppercase
        lower = ch.lower()
        if lower == "o":
            ch_opts.add("0")
        if lower == "i" or lower == "l":
            ch_opts.add("1")
        options.append(sorted(ch_opts))

    # Cartesian product across character options
    results = {"".join(p) for p in itertools.product(*options)}
    return results


def check_word_against_hash(word: str, hashed_password: str) -> bool:
    """Check if the SHA-1 hash of the word matches the given hashed password."""
    for substitution in generate_substitutions(word):
        hashed_word = hashlib.sha1(substitution.encode()).hexdigest()
        if hashed_word == hashed_password:
            return (True, substitution)
    return (False, None)


def main():
    HASHED_PASSWORD = "d54cc1fe76f5186380a0939d2fc1723c44e8a5f7"

    with open("10k-most-common.txt", "r") as file:
        for line in file:
            found, substitution = check_word_against_hash(line.strip(), HASHED_PASSWORD)
            if found:
                print(f"Password found with substitution: {substitution}")
                return

    print("Password not found in the list.")


if __name__ == "__main__":
    main()
