import pandas as pd

def accepted_candidates(candidates: pd.DataFrame, rounds: pd.DataFrame) -> pd.DataFrame:
    candidates_new = candidates.loc[candidates['years_of_exp']>=2]
    merged = pd.merge(candidates_new,rounds, on='interview_id', how='left' )
    merged['year_sum'] = merged.groupby('candidate_id')['score'].transform("sum")
    merged_final = merged[merged['year_sum']>15]
    output = pd.DataFrame(merged_final['candidate_id'])
    output = output.drop_duplicates()
    print(output)
    return output


import pandas as pd

def accepted_candidates(candidates: pd.DataFrame, rounds: pd.DataFrame) -> pd.DataFrame:
    # Approach: Conditional Index, Groupby Sum, inner merge
    # Filtering candidates who have at least two YoE
    candidates = candidates[candidates['years_of_exp'] >= 2]

    # .groupby('interview_id')['score'].sum(), filter for > 15
    rounds = rounds.groupby('interview_id')['score'].sum().reset_index(name='total_score')
    rounds = rounds[rounds['total_score'] > 15]

    # Inner merge on `interview_id`, rounds onto candidates
    result = candidates.merge(rounds, how='inner', on='interview_id')

    # Return `candidate_id`
    return result[['candidate_id']]
    
