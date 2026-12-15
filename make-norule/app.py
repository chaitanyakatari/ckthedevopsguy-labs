from utils import tidy


def add_note(notes, text):
    return notes + [tidy(text)]


if __name__ == "__main__":
    for note in add_note([], "buy milk"):
        print("-", note)
