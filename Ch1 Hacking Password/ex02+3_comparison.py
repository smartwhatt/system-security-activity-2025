import hashlib
import random
import string
import bcrypt
import time
import numpy as np
import seaborn as sns
import matplotlib.pyplot as plt


def generate_string_of_length(length: int) -> str:
    """Generate a random string of the specified length."""
    return "".join(random.choices(string.ascii_letters + string.digits, k=length))


def main():
    password_lengths = [
        1,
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
        65536,
    ]

    result = {}

    hash_functions = [
        hashlib.md5,
        hashlib.sha1,
        hashlib.sha256,
        lambda x: bcrypt.hashpw(x[:72], bcrypt.gensalt()),
    ]

    for length in password_lengths:
        password = generate_string_of_length(length).encode()

        for hash_func in hash_functions:
            measurements = []
            for _ in range(10):
                start_time = time.time()
                hash_func(password)
                end_time = time.time()

                elapsed_time = end_time - start_time
                measurements.append(elapsed_time)
            func_name = (
                hash_func.__name__ if hash_func != bcrypt.hashpw else "bcrypt.hashpw"
            )
            if result.get(func_name) is None:
                result[func_name] = []

            result[func_name].append(
                (sum(measurements) / len(measurements), np.std(measurements))
            )

    print("Hashing Time Results (in seconds):")
    print(f"{'Length':<10}", end="")
    for func_name in result.keys():
        print(f"{func_name:<30}", end="")
    print()

    for i, length in enumerate(password_lengths):
        print(f"{length:<10}", end="")
        for func_name in result.keys():
            print(
                f"{result[func_name][i][0]:<.9f}±{result[func_name][i][1]:<.9f}",
                end="\t",
            )
        print()

    # Plotting the results in 2-column subplots
    n_funcs = len(hash_functions)
    ncols = 2
    nrows = (n_funcs + ncols - 1) // ncols  # ceil division

    fig, axs = plt.subplots(nrows, ncols, figsize=(12, 4 * nrows))
    axs = axs.flatten()  # make indexing uniform

    for idx, (func_name, times) in enumerate(result.items()):
        axs[idx].errorbar(
            password_lengths,
            [t[0] for t in times],
            yerr=[t[1] for t in times],
            fmt="-o",
            label=func_name,
        )
        axs[idx].set_xscale("log")
        axs[idx].set_yscale("log")
        axs[idx].set_xlabel("Password Length")
        axs[idx].set_ylabel("Time Taken (seconds)")
        axs[idx].set_title(f"Hashing Time for {func_name}")
        axs[idx].legend()
        axs[idx].grid(True)

    # Turn off any unused subplots
    for j in range(n_funcs, len(axs)):
        axs[j].axis("off")

    plt.tight_layout()

    plt.savefig("./assets/hashing_time_comparison.png")


if __name__ == "__main__":
    main()
