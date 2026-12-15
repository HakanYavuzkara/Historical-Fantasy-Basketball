using CSV, DataFrames, Statistics

total_dataset = CSV.read("Data/Raw_Data/Player Totals.csv", DataFrame; missingstring="NA")

# We must deal with multiple teams for the same player in a single season situation. Since we don't care about teams, only the multiple team data survives.
# Current idea is when an nTM player is found, we remove next n rows.
# New update, leagues must be tracked for individual stat table creation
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

CSV.write("Data/General_Data/cleaned_totals.csv", total_dataset)


# We will now work on computing the averages for all categories.
total_dataset = CSV.read("Data/General_Data/cleaned_totals.csv", DataFrame; missingstring="NA")
describe(total_dataset)
average_dataset = transform(total_dataset, [[c, :g] => ByRow(/) => Symbol(c, "_per_game") for c in [:mp, :fg, :fga, :x3p, :x3pa, :x2p, :x2pa, :ft, :fta, :orb, :drb, :trb, :ast, :stl, :blk, :tov, :pts]])
CSV.write("Data/General_Data/cleaned_averages.csv", average_dataset)


# We should now compute the mean and std for each season and each category.
# For percentage stats, we will compute mean for further calculations, but also calculate an std of impact scores, 
# with the impact score being (player_mean_makes - season_mean_percent * player_mean_attempts).
# Leauges now separated
average_dataset = CSV.read("Data/General_Data/cleaned_averages.csv", DataFrame; missingstring="NA")
means = DataFrame(season = Int[], league = String[], mp_mean = Float64[], fg_mean = Float64[], fga_mean = Float64[], fg_percent_mean = Float64[], x3p_mean = Float64[], x3pa_mean = Float64[], x3p_percent_mean = Float64[], x2p_mean = Float64[], x2pa_mean = Float64[], x2p_percent_mean = Float64[], ft_mean = Float64[], fta_mean = Float64[], ft_percent_mean = Float64[], orb_mean = Float64[], drb_mean = Float64[], trb_mean = Float64[], ast_mean = Float64[], stl_mean = Float64[], blk_mean = Float64[], tov_mean = Float64[], pts_mean = Float64[])
stds = DataFrame(season = Int[], league = String[],mp_std = Float64[], fg_std = Float64[], fga_std = Float64[], fg_impact_std = Float64[], x3p_std = Float64[], x3pa_std = Float64[], x3p_impact_std = Float64[], x2p_std = Float64[], x2pa_std = Float64[], x2p_impact_std = Float64[], ft_std = Float64[], fta_std = Float64[], ft_impact_std = Float64[], orb_std = Float64[], drb_std = Float64[], trb_std = Float64[], ast_std = Float64[], stl_std = Float64[], blk_std = Float64[], tov_std = Float64[], pts_std = Float64[])
for row in eachrow(average_dataset)
    season = row.season
    league = row.lg
    if !any((means.season .== season) .& (means.league .== league))
        season_data = filter(r -> r.season == season && r.lg == league, average_dataset)

        ft_percent_mean = sum(season_data.ft_per_game) / sum(season_data.fta_per_game)
        ft_impact_std = std(season_data.ft_per_game .- ft_percent_mean .* season_data.fta_per_game)

        fg_percent_mean = sum(season_data.fg_per_game) / sum(season_data.fga_per_game)
        fg_impact_std = std(season_data.fg_per_game .- fg_percent_mean .* season_data.fga_per_game)

        x2p_percent_mean = sum(season_data.x2p_per_game) / sum(season_data.x2pa_per_game)
        x2p_impact_std = std(season_data.x2p_per_game .- x2p_percent_mean .* season_data.x2pa_per_game)

        x3p_percent_mean = sum(season_data.x3p_per_game) / sum(season_data.x3pa_per_game)
        x3p_impact_std = std(season_data.x3p_per_game .- x3p_percent_mean .* season_data.x3pa_per_game)

        push!(means, (season, league, mean(season_data.mp_per_game), mean(season_data.fg_per_game), mean(season_data.fga_per_game), fg_percent_mean, mean(season_data.x3p_per_game), mean(season_data.x3pa_per_game), x3p_percent_mean, mean(season_data.x2p_per_game), mean(season_data.x2pa_per_game), x2p_percent_mean, mean(season_data.ft_per_game), mean(season_data.fta_per_game), ft_percent_mean, mean(season_data.orb_per_game), mean(season_data.drb_per_game), mean(season_data.trb_per_game), mean(season_data.ast_per_game), mean(season_data.stl_per_game), mean(season_data.blk_per_game), mean(season_data.tov_per_game), mean(season_data.pts_per_game)); promote=true)
        push!(stds, (season, league, std(season_data.mp_per_game), std(season_data.fg_per_game), std(season_data.fga_per_game), fg_impact_std, std(season_data.x3p_per_game), std(season_data.x3pa_per_game), x3p_impact_std, std(season_data.x2p_per_game), std(season_data.x2pa_per_game), x2p_impact_std, std(season_data.ft_per_game), std(season_data.fta_per_game), ft_impact_std, std(season_data.orb_per_game), std(season_data.drb_per_game), std(season_data.trb_per_game), std(season_data.ast_per_game), std(season_data.stl_per_game), std(season_data.blk_per_game), std(season_data.tov_per_game), std(season_data.pts_per_game)); promote=true)
    end
end

CSV.write("Data/General_Data/means.csv", means)
CSV.write("Data/General_Data/stds.csv", stds)

# Rest simple, idea for percentages is through impact, which would be (player_mean_makes - season_mean_percent * player_mean_attempts) -  / season_std_percent
z_scores = DataFrame(season = Int[], league = String[], player= String[], mp_z = Float64[], fg_z = Float64[], fga_z = Float64[], fg_percent_z = Float64[], x3p_z = Float64[], x3pa_z = Float64[], x3p_percent_z = Float64[], x2p_z = Float64[], x2pa_z = Float64[], x2p_percent_z = Float64[], ft_z = Float64[], fta_z = Float64[], ft_percent_z = Float64[], orb_z = Float64[], drb_z = Float64[], trb_z = Float64[], ast_z = Float64[], stl_z = Float64[], blk_z = Float64[], tov_z = Float64[], pts_z = Float64[])
for row in eachrow(average_dataset)
    season = row.season
    league = row.lg
    player = row.player
    season_means = filter(r -> r.season == season && r.league == league, means)
    season_stds = filter(r -> r.season == season && r.league == league, stds)
    push!(z_scores, (season, league, player,
        (row.mp_per_game - season_means.mp_mean[1]) / season_stds.mp_std[1],

        (row.fg_per_game - season_means.fg_mean[1]) / season_stds.fg_std[1],
        (row.fga_per_game - season_means.fga_mean[1]) / season_stds.fga_std[1],
        (row.fg_per_game - season_means.fg_percent_mean[1] * row.fga_per_game) / season_stds.fg_impact_std[1],

        (row.x3p_per_game - season_means.x3p_mean[1]) / season_stds.x3p_std[1],
        (row.x3pa_per_game - season_means.x3pa_mean[1]) / season_stds.x3pa_std[1],
        (row.x3p_per_game - season_means.x3p_percent_mean[1] * row.x3pa_per_game) / season_stds.x3p_impact_std[1],

        (row.x2p_per_game - season_means.x2p_mean[1]) / season_stds.x2p_std[1],
        (row.x2pa_per_game - season_means.x2pa_mean[1]) / season_stds.x2pa_std[1],
        (row.x2p_per_game - season_means.x2p_percent_mean[1] * row.x2pa_per_game) / season_stds.x2p_impact_std[1],

        (row.ft_per_game - season_means.ft_mean[1]) / season_stds.ft_std[1],
        (row.fta_per_game - season_means.fta_mean[1]) / season_stds.fta_std[1],
        (row.ft_per_game - season_means.ft_percent_mean[1] * row.fta_per_game) / season_stds.ft_impact_std[1],

        (row.orb_per_game - season_means.orb_mean[1]) / season_stds.orb_std[1],
        (row.drb_per_game - season_means.drb_mean[1]) / season_stds.drb_std[1],
        (row.trb_per_game - season_means.trb_mean[1]) / season_stds.trb_std[1],
        (row.ast_per_game - season_means.ast_mean[1]) / season_stds.ast_std[1],
        (row.stl_per_game - season_means.stl_mean[1]) / season_stds.stl_std[1],
        (row.blk_per_game - season_means.blk_mean[1]) / season_stds.blk_std[1],
        -(row.tov_per_game - season_means.tov_mean[1]) / season_stds.tov_std[1],
        (row.pts_per_game - season_means.pts_mean[1]) / season_stds.pts_std[1]
    ); promote=true)
end

CSV.write("Data/Player_Z_Scores/z_scores.csv", z_scores)
