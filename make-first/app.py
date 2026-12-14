def add_note(notes, text):
    return notes + [text]


if __name__ == "__main__":
    for note in add_note([], "buy milk"):
        print("-", note)
