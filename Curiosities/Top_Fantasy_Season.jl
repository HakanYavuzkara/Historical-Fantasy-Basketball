using CSV, DataFrames, Statistics, DataStructures

z_scores = CSV.read("Data/Player_Z_Scores/z_scores.csv", DataFrame)

# Probably Priority Queue used, since I will only take into account top 200 and rest is not important

#cats_used = [:mp, :fg, :fga, :x3p, :x3pa, :x2p, :x2pa, :ft, :fta, :orb, :drb, :trb, :ast, :stl, :blk, :tov, :pts]
cats_used = [:mp, :fg, :fg_percent, :x3p, :ft_percent, :trb, :ast, :stl, :blk, :tov, :pts] #11-cat
#cats_used = [:fg_percent, :x3p, :ft_percent, :trb, :ast, :stl, :blk, :tov, :pts] #9-cat
cat_weights = Dict(:mp => 1, :fg => 1, :fg_percent => 1, :x3p => 1, :ft => 1, :ft_percent => 1, :trb => 1, :ast => 1, :stl => 1, :blk => 1, :tov => 0.25, :pts => 1)

#NBA eras: 1947-1950, 1951 (TRB added), 1952-1973 (MP added), 1974-1977 (STL, BLK, ORB, DRB added), 1978-1979 (TOV added), 1980-2026 (3PT added)
nba_eras = Dict(
    "Pre-history" => (1947, 1950),
    "TRB_added" => (1951, 1951),
    "MP_added" => (1952, 1973),
    "STL_BLK_ORB_DRB_added" => (1974, 1977),
    "TOV_added" => (1978, 1979),
    "3PT_added" => (1980, 2026)
)
#Implement input output here for season start and end
# either era choose or season range.

era = missing # choose era or season range #"3PT_added"
input_season_start = 1940
input_season_end = 2026
season_start = ismissing(era) ? input_season_start : nba_eras[era][1]
season_end = ismissing(era) ? input_season_end : nba_eras[era][2]
n = 200 # make selections 100, 250, 500, 1000
leagues = ["NBA", "BAA", "ABA"] #"NBA", "BAA", "ABA"
punt = 1

top = true

# I SHOULD TOTALLY DO top vs not inside and not write the same things twice !!!!

if top
    top_n = PriorityQueue{Tuple, Float64}()
    # Every player season
    for row in eachrow(z_scores)
        season = row.season
        if season < season_start || season > season_end || !(row.league in leagues) #skip seasons and leagues
            continue
        end
        player = row.player
        league = row.league
        # Probabily not best data structure to use for this but ehh
        punts = PriorityQueue{Symbol, Float64}(Base.Reverse)
        score = 0.0

        #Across all categories
        for cat in cats_used
            z = row[Symbol(string(cat, "_z"))]
            ismissing(z) && continue
            cat_score = cat_weights[cat] * z
            # PUNTING: This is probably not the best way to handle punting, but it is ok.
            if punt > 0 && cat_score < 0
                length(punts) < punt ? push!(punts, cat => cat_score) : (cat_score < first(punts)[2] && (popfirst!(punts); push!(punts, cat => cat_score)))
            end
            cat_score = haskey(punts, cat) ? 0.0 : cat_score
            score += cat_score
        end
        vals = [round(row[Symbol(string(cat, "_z"))], digits = 2) for cat in cats_used]
        key = (season, league, player, (haskey(punts, cat) ? string(v, "*") : v for (cat, v) in zip(cats_used, vals))...)
        length(top_n) < n ? push!(top_n, key => score) : (score > first(top_n)[2] && (popfirst!(top_n); push!(top_n, key => score)))
    end

    top = reverse([popfirst!(top_n) for _ in 1:length(top_n)])   # best first
    cols = [:season; :league; :player; cats_used; :score]
    df_top = DataFrame()

    df_top.season = [k[1] for (k, s) in top]
    df_top.league = [k[2] for (k, s) in top]
    df_top.player = [k[3] for (k, s) in top]
    for (i, cat) in enumerate(cats_used)
        df_top[!, Symbol(string(cat, "_z"))] = [k[i + 3] for (k, s) in top]   # categories start at position 4 in the tuple
    end
    df_top.score = [round(s, digits = 2) for (k, s) in top]
    CSV.write("Data/Final_Curiosities/top_n.csv", df_top)




else
    bottom_n = PriorityQueue{Tuple, Float64}(Base.Reverse)

    for row in eachrow(z_scores)
        season = row.season
        if season < season_start || season > season_end || !(row.league in leagues) #skip seasons
            continue
        end
        player = row.player
        league = row.league
        score = 0.0
        # Probabily not best data structure to use for this but ehh
        punts = PriorityQueue{Symbol, Float64}(Base.Reverse)
        for cat in cats_used
            z = row[Symbol(string(cat, "_z"))]
            cat_score = cat_weights[cat] * z
            # PUNTING: This is probably not the best way to handle punting, but it is ok.
            if cat_score < 0
                length(punts) < punt ? push!(punts, cat => cat_score) : (cat_score < first(punts)[2] && (popfirst!(punts); push!(punts, cat => cat_score)))
            end
            cat_score = !haskey(punts, cat) ? cat_score : 0.0
            !ismissing(z) && (score += cat_score)
        end
        length(bottom_n) < n ? push!(bottom_n, (season, league, player, (row[Symbol(string(cat, "_z"))] for cat in cats_used)...) => score) : (score < first(bottom_n)[2] && (popfirst!(bottom_n); push!(bottom_n, (season, league, player, (row[Symbol(string(cat, "_z"))] for cat in cats_used)...) => score)))
    end

    bottom = reverse([popfirst!(bottom_n) for _ in 1:length(bottom_n)])   # worst first
    cols = [:season; :league; :player; cats_used; :score]
    df_bottom = DataFrame()
    df_bottom.season = [k[1] for (k, s) in bottom]
    df_bottom.league = [k[2] for (k, s) in bottom]
    df_bottom.player = [k[3] for (k, s) in bottom]
    for (i, cat) in enumerate(cats_used)
        df_bottom[!, Symbol(string(cat, "_z"))] = [k[i + 3] for (k, s) in bottom]   # categories start at position 4 in the tuple
    end
    df_bottom.score = [s for (k, s) in bottom]
    for col in names(df_bottom, Union{Missing, Float64})
        df_bottom[!, col] = round.(df_bottom[!, col], digits = 2)
    end
    CSV.write("Data/Final_Curiosities/bottom_n.csv", df_bottom)
end



    
    

