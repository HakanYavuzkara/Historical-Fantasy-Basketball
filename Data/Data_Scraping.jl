using CSV, DataFrames, Statistics

#=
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


# We will now work on computing the averages for all categories.
# total_dataset = CSV.read("Data/cleaned_totals.csv", DataFrame; missingstring="NA")
describe(total_dataset)
average_dataset = transform(total_dataset, [[c, :g] => ByRow(/) => Symbol(c, "_per_game") for c in [:mp, :fg, :fga, :x3p, :x3pa, :x2p, :x2pa, :ft, :fta, :orb, :drb, :trb, :ast, :stl, :blk, :tov, :pts]])
CSV.write("Data/cleaned_averages.csv", average_dataset)
=#

# We should now compute the mean and std for each season and each category.
average_dataset = CSV.read("Data/cleaned_averages.csv", DataFrame; missingstring="NA")
means = DataFrame(season = Int[], mp_mean = Float64[], fg_mean = Float64[], fga_mean = Float64[], x3p_mean = Float64[], x3pa_mean = Float64[], x2p_mean = Float64[], x2pa_mean = Float64[], ft_mean = Float64[], fta_mean = Float64[], orb_mean = Float64[], drb_mean = Float64[], trb_mean = Float64[], ast_mean = Float64[], stl_mean = Float64[], blk_mean = Float64[], tov_mean = Float64[], pts_mean = Float64[])
stds = DataFrame(season = Int[], mp_std = Float64[], fg_std = Float64[], fga_std = Float64[], x3p_std = Float64[], x3pa_std = Float64[], x2p_std = Float64[], x2pa_std = Float64[], ft_std = Float64[], fta_std = Float64[], orb_std = Float64[], drb_std = Float64[], trb_std = Float64[], ast_std = Float64[], stl_std = Float64[], blk_std = Float64[], tov_std = Float64[], pts_std = Float64[])

for row in eachrow(average_dataset)
    season = row.season
    if !(season in means.season)
        season_data = filter(r -> r.season == season, average_dataset)
        push!(means, (season, mean(season_data.mp_per_game), mean(season_data.fg_per_game), mean(season_data.fga_per_game), mean(season_data.x3p_per_game), mean(season_data.x3pa_per_game), mean(season_data.x2p_per_game), mean(season_data.x2pa_per_game), mean(season_data.ft_per_game), mean(season_data.fta_per_game), mean(season_data.orb_per_game), mean(season_data.drb_per_game), mean(season_data.trb_per_game), mean(season_data.ast_per_game), mean(season_data.stl_per_game), mean(season_data.blk_per_game), mean(season_data.tov_per_game), mean(season_data.pts_per_game)); promote=true)
        push!(stds, (season, std(season_data.mp_per_game), std(season_data.fg_per_game), std(season_data.fga_per_game), std(season_data.x3p_per_game), std(season_data.x3pa_per_game), std(season_data.x2p_per_game), std(season_data.x2pa_per_game), std(season_data.ft_per_game), std(season_data.fta_per_game), std(season_data.orb_per_game), std(season_data.drb_per_game), std(season_data.trb_per_game), std(season_data.ast_per_game), std(season_data.stl_per_game), std(season_data.blk_per_game), std(season_data.tov_per_game), std(season_data.pts_per_game)); promote=true)
    end
end

CSV.write("Data/means.csv", means)
CSV.write("Data/stds.csv", stds)