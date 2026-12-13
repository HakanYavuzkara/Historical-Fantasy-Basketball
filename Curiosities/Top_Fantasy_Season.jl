using CSV, DataFrames, Statistics, DataStructures

# Probably Priority Queue used, since I will only take into account top 200 and rest is not important

#cats_used = [:mp, :fg, :fga, :x3p, :x3pa, :x2p, :x2pa, :ft, :fta, :orb, :drb, :trb, :ast, :stl, :blk, :tov, :pts]
cats_used = [:mp, :fg, :fg_percent, :x3p, :ft, :ft_percent, :trb, :ast, :stl, :blk, :tov, :pts]
cat_weights = Dict(:mp => 1, :fg => 1, :fg_percent => 1, :x3p => 1, :ft => 1, :ft_percent => 1, :trb => 1, :ast => 1, :stl => 1, :blk => 1, :tov => 0.25, :pts => 1)
z_scores = CSV.read("Data/z_scores.csv", DataFrame)

n = 200
top = false

if top
    top_n = PriorityQueue{Tuple, Float64}()
    

    for row in eachrow(z_scores)
        season = row.season
        player = row.player
        score = 0.0
        for cat in cats_used
            z = row[Symbol(string(cat, "_z"))]
            !ismissing(z) && (score += cat_weights[cat] * z)
        end
        length(top_n) < n ? push!(top_n, (season, player, (row[Symbol(string(cat, "_z"))] for cat in cats_used)...) => score) : (score > first(top_n)[2] && (popfirst!(top_n); push!(top_n, (season, player, (row[Symbol(string(cat, "_z"))] for cat in cats_used)...) => score)))
    end

    top = reverse([popfirst!(top_n) for _ in 1:length(top_n)])   # best first
    cols = [:season; :player; cats_used; :score]
    df_top = DataFrame()

    df_top.season = [k[1] for (k, s) in top]
    df_top.player = [k[2] for (k, s) in top]
    for (i, cat) in enumerate(cats_used)
        df_top[!, Symbol(string(cat, "_z"))] = [k[i + 2] for (k, s) in top]   # categories start at position 3 in the tuple
    end
    df_top.score = [s for (k, s) in top]
    for col in names(df_top, Union{Missing, Float64})
        df_top[!, col] = round.(df_top[!, col], digits = 2)
    end
    CSV.write("Data/top_n.csv", df_top)
else
    bottom_n = PriorityQueue{Tuple, Float64}(Base.Reverse)

    for row in eachrow(z_scores)
        season = row.season
        player = row.player
        score = 0.0
        for cat in cats_used
            z = row[Symbol(string(cat, "_z"))]
            !ismissing(z) && (score += cat_weights[cat] * z)
        end
        length(bottom_n) < n ? push!(bottom_n, (season, player, (row[Symbol(string(cat, "_z"))] for cat in cats_used)...) => score) : (score < first(bottom_n)[2] && (popfirst!(bottom_n); push!(bottom_n, (season, player, (row[Symbol(string(cat, "_z"))] for cat in cats_used)...) => score)))
    end

    bottom = reverse([popfirst!(bottom_n) for _ in 1:length(bottom_n)])   # worst first
    cols = [:season; :player; cats_used; :score]
    df_bottom = DataFrame()
    df_bottom.season = [k[1] for (k, s) in bottom]
    df_bottom.player = [k[2] for (k, s) in bottom]
    for (i, cat) in enumerate(cats_used)
        df_bottom[!, Symbol(string(cat, "_z"))] = [k[i + 2] for (k, s) in bottom]   # categories start at position 3 in the tuple
    end
    df_bottom.score = [s for (k, s) in bottom]
    for col in names(df_bottom, Union{Missing, Float64})
        df_bottom[!, col] = round.(df_bottom[!, col], digits = 2)
    end
    CSV.write("Data/bottom_n.csv", df_bottom)
end



    
    

