using CSV, DataFrames

total_dataset = CSV.read("Data/Player Totals.csv", DataFrame)

# We must deal with multiple teams for the same player in a single season situation. Since we don't care about teams, only the multiple team data survives.
# Current idea is when an nTM player is found, we remove next n rows.
function remove_multiple_team_rows!(total_dataset)
    total = size(total_dataset)[1]
    i=1
    rows_to_delete = Int[]
    while i <= total
        team = total_dataset.team[i]
        if occursin(r"^\dTM$", team)
            n = parse(Int, team[1])
            append!(rows_to_delete, i+1:i+n)
            i += n
        end
        i += 1
    end
    deleteat!(total_dataset, rows_to_delete)
end
remove_multiple_team_rows!(total_dataset)


# Players who played less than N_games_threshold games in a season are eliminated.
N_games_threshold = 40
total_dataset = filter(row -> row.g >= N_games_threshold, total_dataset)

CSV.write("Data/cleaned_totals.csv", total_dataset)