import pandas as pd

users = pd.read_csv(
    "import/users.dat",
    sep="::",
    engine="python",
    header=None,
    names=["userId", "gender", "age", "occupation", "zipCode"],
)

users.to_csv("import/users.csv", index=False)

movies = pd.read_csv(
    "import/movies.dat",
    sep="::",
    engine="python",
    header=None,
    names=["movieId", "title", "genres"],
    encoding="latin1",
)

movies.to_csv("import/movies.csv", index=False)

ratings = pd.read_csv(
    "import/ratings.dat",
    sep="::",
    engine="python",
    header=None,
    names=["userId", "movieId", "rating", "timestamp"],
    nrows=200_000
)

ratings.to_csv("import/ratings.csv", index=False)

movies = pd.read_csv("import/movies.csv")

movie_genres = []
genres = set()

for _, row in movies.iterrows():
    for genre in row["genres"].split("|"):
        genres.add(genre)
        movie_genres.append({
            "movieId": row["movieId"],
            "genre": genre
        })

genres_df = pd.DataFrame(sorted(genres), columns=["name"])
movie_genres_df = pd.DataFrame(movie_genres)

genres_df.to_csv("import/genres.csv", index=False)

movie_genres_df.to_csv("import/movie_genres.csv", index=False)
