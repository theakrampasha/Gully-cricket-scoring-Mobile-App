package com.gallicricket.backend.service;

import com.gallicricket.backend.model.BallEvent;
import com.gallicricket.backend.model.WicketType;
import org.springframework.stereotype.Component;

import java.util.Random;

@Component
public class CommentaryGenerator {

    private final Random random = new Random();

    private final String[] dotCommentaries = {
            "Defended cleanly on the front foot! Bowler gives a sharp gully stare.",
            "Swing and a miss! Ball whispers past the wooden wicket.",
            "Solid block towards point. Fielder slides on the tarmac, no run.",
            "Beaten by the bounce off the uneven street patch!",
            "Tapped straight back to the bowler. Dot ball."
    };

    private final String[] singleCommentaries = {
            "Quick dab past the parked bike for a brisk single!",
            "Pushed to long-on with soft hands. Easy single taken.",
            "Terrific sprint between the slippers! 1 run added.",
            "Tucked off the pads towards square leg for one."
    };

    private final String[] twoRunsCommentaries = {
            "Driven into the alley gap! Superb running between wickets for two.",
            "Flicked through midwicket, calls for two and makes it safely!",
            "Misfield near the boundary chalk! Sneaky two runs taken."
    };

    private final String[] fourCommentaries = {
            "⚡ CRACK! Smashed between two scooters for a glorious FOUR!",
            "Driven exquisitely through extra cover! Tarmac scorcher to the boundary!",
            "Short ball punished! Pulled like a rocket past square leg for 4!",
            "Chalk line crossed! Pure timing and placement for a stylish FOUR!"
    };

    private final String[] sixCommentaries = {
            "🚀 OUT OF THE GULLY! Straight into Sharma Ji's first floor balcony! HUGE SIX!",
            "💥 MAXIMUM! Clean strike, cleared the electric wires and the rooftop!",
            "MONSTER HIT! That ball is lost in the next mohalla! 6 RUNS!",
            "Sweet sound of willow! Lofted straight back over the bowler for a colossal SIX!"
    };

    public String generate(BallEvent event) {
        String batter = event.getStrikerName() != null ? event.getStrikerName() : "Batter";
        String bowler = event.getBowlerName() != null ? event.getBowlerName() : "Bowler";

        if (event.isWicket()) {
            WicketType wt = event.getWicketType();
            if (wt == WicketType.ONE_TIP_ONE_HAND) {
                return "🧤 OUT! ONE-TIP ONE-HAND! Fielder plucked it cleanly off the first bounce! Gully cricket justice served!";
            } else if (wt == WicketType.BOWLED) {
                return "🔥 TIMBER! Middle wooden plank sent cartwheeling! " + bowler + " castles " + batter + "!";
            } else if (wt == WicketType.ROOFTOP_LOST_BALL) {
                return "🏠 OUT & PENALTY! Smashed directly onto the terrace window! Batter is OUT and has to go climb the roof!";
            } else if (wt == WicketType.RUN_OUT) {
                return "🚨 RUN OUT! Direct hit on the single-brick stump! " + batter + " falls inches short of the crease line!";
            } else if (wt == WicketType.CAUGHT) {
                return "✋ CAUGHT! Skied high into the street sky, safe pair of hands underneath! " + batter + " departs!";
            } else if (wt == WicketType.STUMPED) {
                return "⚡ STUMPED! Dragged the foot out of the chalk crease, keeper whips the bails off in a flash!";
            } else {
                return "💥 WICKET! " + batter + " is OUT! Huge celebration breaks out in the street!";
            }
        }

        switch (event.getExtraType()) {
            case WIDE:
                return "↔️ WIDE BALL! Slid way outside the off-stump line, umpire signals extra run.";
            case NO_BALL:
                return "🚨 NO BALL! Bowler overstepped the chalk line! Free hit opportunity coming up!";
            case BYE:
                return "Sneaky bye taken! Keeper couldn't gather the bouncing ball.";
            case LEG_BYE:
                return "Deflected off the pad, bat didn't touch it. 1 leg-bye taken.";
            default:
                break;
        }

        int runs = event.getRunsBatter();
        if (runs == 0) {
            return dotCommentaries[random.nextInt(dotCommentaries.length)];
        } else if (runs == 1) {
            return singleCommentaries[random.nextInt(singleCommentaries.length)];
        } else if (runs == 2 || runs == 3) {
            return twoRunsCommentaries[random.nextInt(twoRunsCommentaries.length)];
        } else if (runs == 4) {
            return fourCommentaries[random.nextInt(fourCommentaries.length)];
        } else if (runs >= 6) {
            return sixCommentaries[random.nextInt(sixCommentaries.length)];
        }

        return runs + " runs added to the score!";
    }
}
