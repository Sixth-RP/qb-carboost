Config = {
    -- List of vehicles that can be boosted
    Vehicles = {
        {model = 'adder', reward = 5000, difficulty = 'hard'},
        {model = 'sultan', reward = 3000, difficulty = 'medium'},
        {model = 'banshee', reward = 4000, difficulty = 'medium'},
        {model = 'infernus', reward = 6000, difficulty = 'hard'},
        {model = 'bullet', reward = 4500, difficulty = 'medium'},
        {model = 'turismo2', reward = 5500, difficulty = 'hard'},
        {model = 'zentorno', reward = 7000, difficulty = 'hard'},
        {model = 'voltic', reward = 3500, difficulty = 'easy'},
        {model = 'vacca', reward = 5000, difficulty = 'medium'},
        {model = 'osiris', reward = 8000, difficulty = 'hard'}
    },

    -- Locations
    Locations = {
        start = vector3(-1159.0, -2047.0, 13.0),  -- Near airport or something, adjust as needed
        dropoff = vector3(1698.0, 3271.0, 41.0)   -- Sandy Shores or similar
    },

    -- Hotwire time in milliseconds
    HotwireTime = 10000,

    -- Cooldown between boosts in seconds
    Cooldown = 300,

    -- Chance to alert police (0-100)
    PoliceAlertChance = 50,

    -- Required job or item to start boost (leave empty for anyone)
    RequiredJob = '',  -- e.g., 'criminal'

    -- Reward type: 'cash' or 'bank'
    RewardType = 'cash'
}