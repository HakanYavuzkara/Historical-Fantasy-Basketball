using CSV, DataFrames, Statistics, DataStructures

#Probabibly Priority Queue again, but I will just have player, season, cat, and score this time, so should be easier.

cats_used = [:mp, :fg, :fg_percent, :x3p, :ft_percent, :trb, :ast, :stl, :blk, :tov, :pts]
cat_weights = Dict(:mp => 1, :fg => 1, :fg_percent => 1, :x3p => 1, :ft => 1, :ft_percent => 1, :trb => 1, :ast => 1, :stl => 1, :blk => 1, :tov => 0.25, :pts => 1)
z_scores = CSV.read("Data/Player_Z_scores/z_scores.csv", DataFrame)

n=200

top_n = PriorityQueue{Tuple, Float64}()
bottom_n = PriorityQueue{Tuple, Float64}(Base.Reverse)
for row in eachrow(z_scores)
    season = row.season
    player = row.player
    league = row.league
    for cat in cats_used
        z = row[Symbol(string(cat, "_z"))]
        # I really wonder if there is a simpler way to make a comparator < or > based on a boolean hmm
        !ismissing(z) && (length(top_n) < n ? push!(top_n, (season, player, league, cat, z) => z) : (z > first(top_n)[2] && (popfirst!(top_n); push!(top_n, (season, player, league, cat, z) => z))))
        !ismissing(z) && (length(bottom_n) < n ? push!(bottom_n, (season, player, cat, z) => z) : (z < first(bottom_n)[2] && (popfirst!(bottom_n); push!(bottom_n, (season, player, cat, z) => z))))
    end
end

cols = [:season; :player; :league; :cat; :score]

#build top
top = reverse([popfirst!(top_n) for _ in 1:length(top_n)])   # best first
df_top = DataFrame()
df_top.season = [k[1] for (k, s) in top]
df_top.player = [k[2] for (k, s) in top]
df_top.league = [k[3] for (k, s) in top]
df_top.cat = [k[4] for (k, s) in top]
df_top.score = [s for (k, s) in top]
CSV.write("Data/Final_Curiosities/top_n_for_cat.csv", df_top)

#build bottom

bottom = reverse([popfirst!(bottom_n) for _ in 1:length(bottom_n)])   # worst first
df_bottom = DataFrame()
df_bottom.season = [k[1] for (k, s) in bottom]
df_bottom.player = [k[2] for (k, s) in bottom]
df_bottom.cat = [k[3] for (k, s) in bottom]
df_bottom.score = [s for (k, s) in bottom]
CSV.write("Data/Final_Curiosities/bottom_n_for_cat.csv", df_bottom)