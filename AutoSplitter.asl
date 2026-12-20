state("DarknessWithin")
{
    string64 scene : 0x175128, 0x2678, 0x1C, 0x0;
}

startup
{
    vars.splitScenes = new List<Tuple<string, string, string, string[]>>
    {
        // items
        Tuple.Create("[INV-TODO] On basement key pickup", "cfield/bedroom/02/table", "cfield/bedroom/02", (string[])null),
        Tuple.Create("[INV-TODO] P.A.D GET", "cfield/well_room/07", "cfield/well_room/06", (string[])null),
        // Tuple.Create("[INV-TODO] P.A.D HACKED", "howard/bedroom/02", "cfield/well_room/04", (string[])null),
        
        // nightmares
        Tuple.Create("Nightmare 1 - Start", "", "howard/bedroom/04", new[] { "cfield/well_room/04" }),
        Tuple.Create("Nightmare 1 - Done", "howard/hall/01", "hospital", (string[])null),
        
        Tuple.Create("Nightmare 2 - Start", "howard/bedroom/02", "cfield/well_room/04", (string[])null),
        Tuple.Create("Nightmare 2 - Done", "beneath_the_well/interior/11/cls/recess/inside", "howard/bedroom/04", (string[])null),
        
        Tuple.Create("Nightmare 3 - Start", "", "eclipse_dream", (string[])null),
        Tuple.Create("Nightmare 3 - Done", "eclipse_dream", "howard/bedroom/04", (string[])null),
        

        Tuple.Create("Nightmare 4 - Start", "", "mushroomcult_cave/01", (string[])null),
        Tuple.Create("Nightmare 4 - Done", "mushroomcult_cave/03", "howard/bedroom/04", (string[])null),

        Tuple.Create("Nightmare 5 - Start", "cfield/dining_room/01", "wall_of_sleep/hall/01", (string[])null),
        Tuple.Create("Nightmare 5 - Done", "", "howard/bedroom/04", new[] { "wall_of_sleep/nemesis/01", "wall_of_sleep/nemesis/02" }),
        
        // map
        Tuple.Create("Loath Nolder's Office", "intros", "loath_nolder/01", (string[])null),
        Tuple.Create("Clark Field's Residence", "intros", "cfield/entrance/01", (string[])null),

        Tuple.Create("Ivar Bergen's Cabin", "intros", "ibergen/outside/01", (string[])null),
        Tuple.Create("Ivar's Secret Basement", "ibergen/indoor/bedroom/02/trapdoor", "ibergen/galleries/entrance/01", (string[])null),

        Tuple.Create("Edward Braunbell's Mansion", "intros", "ebraunbell/garden/01", (string[])null),
        
        Tuple.Create("Edward Braunbell's Mansion basement - Start", "ebraunbell/hall/05", "ebraunbell/galleries/01", (string[])null),
        Tuple.Create("Edward Braunbell's Mansion basement - Done", "ebraunbell/cave/01", "ebraunbell/hall/02", new[] { "ebraunbell/galleries/01" }),

        Tuple.Create("The Cemetery", "intros", "unknown_building/entrance/01", (string[])null),
        Tuple.Create("The Cemetery well - Start", "unknown_building/crypts/final_chamber/04", "beneath_the_well/interior/02", (string[])null),
        Tuple.Create("The Cemetery church - Start", "unknown_building/north_part/02", "unknown_building/north_building/01", (string[])null),
        Tuple.Create("The Cemetery church - Done", "unknown_building/north_building/01", "unknown_building/north_part/02", (string[])null),

    };

    settings.Add("splits", true, "Splits");
    foreach (var s in vars.splitScenes)
    {
        settings.Add(s.Item1, true, s.Item1, "splits");
    }

    vars.completedSplits = new HashSet<string>();
    vars.visitedScenes = new HashSet<string>();
}

init
{
    vars.completedSplits.Clear();
    vars.visitedScenes.Clear();
}

onReset
{
    vars.completedSplits.Clear();
    vars.visitedScenes.Clear();
}

update
{
    if (old.scene != current.scene && !string.IsNullOrEmpty(current.scene))
    {
        vars.visitedScenes.Add(current.scene);
        print("[MEW] Scene: old('" + old.scene + "') -> new('" + current.scene + "')");
    }
}

start
{
    if (old.scene != current.scene && old.scene == "mainmenu" && current.scene != "loadsave")
    {
        vars.completedSplits.Clear();
        vars.visitedScenes.Clear();
        return true;
    }
}

split
{
    if (old.scene == current.scene) {
        return false;
    }

    foreach (var s in vars.splitScenes)
    {
        string name = s.Item1;
        string fromScene = s.Item2;
        string toScene = s.Item3;
        string[] reqs = s.Item4;

        if (vars.completedSplits.Contains(name) || !settings[name]) {
            continue;
        }

        bool matchesFrom = string.IsNullOrEmpty(fromScene) || string.Equals(fromScene, old.scene, StringComparison.Ordinal);
        bool matchesTo = string.Equals(toScene, current.scene, StringComparison.Ordinal);

        if (!matchesFrom || !matchesTo) {
            continue;
        }

        if (reqs != null)
        {
            bool meetsConditions = true;
            foreach (string reqScene in reqs)
            {
                if (!vars.visitedScenes.Contains(reqScene))
                {
                    meetsConditions = false;
                    break;
                }
            }
            
            if (!meetsConditions) {
                continue;
            }
        }

        vars.completedSplits.Add(name);
        print("[MEW] SPLIT: " + name);
        return true;
    }

    return false;
}