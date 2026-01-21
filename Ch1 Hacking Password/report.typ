#import "@preview/zero:0.6.0": format-table, num, zi

#set page(paper: "a4", header: [
  22190413 System Security #h(1fr) Smart Wattanapornmongkol 6738249221
])

#set text(
  font: "New Computer Modern",
  size: 10pt,
)

#set par(
  justify: true,
  leading: 0.52em,
)

#set document(
  title: "Activity I-Hacking Passwords",
)

#set heading(numbering: (..nums) => {
  // Take only the last number in the hierarchy, convert to Upper Roman
  let roman_num = numbering("I", ..nums)
  [Exercise #roman_num.]
})

#title()

= Prebuilt Wordlist Attack

Given the SHA1 hashed password `d54cc1fe76f5186380a0939d2fc1723c44e8a5f7`, after running a brute-force attack using a prebuilt wordlist, the password is found to be `ThaiLanD`.

The code used to perform this attack is as follows:

```python
import hashlib
import itertools


def generate_substitutions(word: str) -> set:
    """Generate all possible substitutions for a word.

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
```

= Hashing algorithms comparison

To compare the performance of different hashing algorithms, we can measure the time taken to hash a $50$-length password using SHA-1, MD5, and bcrypt with each password being randomly generated and the results averaged over 10 runs.

The following table summarizes the results:

#figure(
  caption: "Comparison of Hashing Algorithms",

  table(
    columns: (auto, auto),
    inset: 10pt,
    align: horizon,
    table.header([*Hashing Algorithm*], [*Time Taken (seconds)*]),
    [MD5], num("0.000001431+-0.000003602", exponent: "sci"),
    [SHA-1], num("0.000000429+-0.000000714", exponent: "sci"),
    [SHA-256], num("0.000000429+-0.000000714", exponent: "sci"),
    [bcrypt (cost=12)], num("0.377433228+-0.001178660", exponent: "sci"),
  ),
) <comparison-table>

From @comparison-table, we can observe that MD5 is the fastest hashing algorithm among those tested, followed closely by SHA-1 and SHA-256. Bcrypt, on the other hand, is significantly slower due to its design for security rather than speed, making it more suitable for password hashing where resistance to brute-force attacks is essential.

= Hashing algorithm scaling

To analyze how the time taken to hash a password scales with the length of the password, we can measure the time taken to hash passwords of varying lengths (1,
16,
32,
64,
72,
73,
128,
256,
512,
1024,
4096,
8192,
16384,
32768,
65536, characters) using SHA-1, MD5, SHA-256 and bcrypt. The results are averaged over 10 runs for each length.

The following figure summarizes the results:

#figure(
  caption: "Hashing Time vs. Password Length",
  image("assets/hashing_time_comparison.png", width: 80%),
) <scaling-figure>

@scaling-figure illustrates that as the password length increases, the time taken to hash the password also increases for the traditional hashing algorithms (MD5, SHA-1, SHA-256). However, bcrypt shows a more constant time as it requires truncating passwords longer than 72 characters, which is evident from the plateau in the graph for bcrypt beyond this length. This behavior highlights bcrypt's design focus on security rather than speed, making it a preferred choice for password hashing despite its slower performance compared to other algorithms.

= Brute-forcing Bcrypt-hashed Passwords

Brute-forcing bcrypt-hashed passwords with a wordlist and substitution attack is not possible due to bcrypt's salting mechanism and computational cost. Each password is hashed with a unique salt making identical passwords hash differently.

= Brute-forcing Bcrypt-hashed Passwords with Rainbow Tables

Similarly, brute-forcing bcrypt-hashed passwords using rainbow tables is also not feasible. The unique salt for each password means that precomputed hash values in rainbow tables cannot be effectively used, as the same password will yield different hashes depending on the salt used during hashing. This significantly increases the complexity and storage requirements for rainbow tables, rendering them impractical for attacking bcrypt-hashed passwords.

= Database design for secure password storage

When designing a database for secured password storage, the following considerations should be taken into account:
+ Use strong hashing algorithms like bcrypt, Argon2, or PBKDF2 that are designed for password hashing and include salting and multiple iterations to enhance security.
+ Store only the hashed passwords and never the plaintext passwords as this minimizes the risk in case of a data breach.
+ Minimizes read permissions to the password storage table to reduce the risk of unauthorized access.

