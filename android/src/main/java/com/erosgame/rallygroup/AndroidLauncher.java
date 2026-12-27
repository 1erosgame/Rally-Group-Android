package com.erosgame.rallygroup;

import android.os.Bundle;
import android.view.Gravity;
import android.widget.ScrollView;
import android.widget.TextView;
import com.badlogic.gdx.backends.android.AndroidApplication;
import com.badlogic.gdx.backends.android.AndroidApplicationConfiguration;

public class AndroidLauncher extends AndroidApplication {
    private void showStartupFailure(final Throwable error) {
        runOnUiThread(() -> {
            StringBuilder details = new StringBuilder();
            details.append("RALLY GROUP - ERROR AL INICIAR\\n\\n");
            details.append(error.getClass().getName()).append("\\n");
            details.append(String.valueOf(error.getMessage())).append("\\n\\n");
            for (StackTraceElement item : error.getStackTrace()) {
                details.append("at ").append(item.toString()).append("\\n");
            }
            TextView message = new TextView(this);
            message.setText(details.toString());
            message.setTextColor(0xffffffff);
            message.setTextSize(14);
            message.setPadding(28, 28, 28, 28);
            message.setGravity(Gravity.TOP | Gravity.START);
            ScrollView scroll = new ScrollView(this);
            scroll.setBackgroundColor(0xff151515);
            scroll.addView(message);
            setContentView(scroll);
        });
    }

    @Override public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        Thread.setDefaultUncaughtExceptionHandler((thread, error) -> {
            showStartupFailure(error);
        });
        try {
            AndroidApplicationConfiguration config = new AndroidApplicationConfiguration();
            config.useAccelerometer = false;
            config.useCompass = false;
            config.useWakelock = true;
            initialize(new RallyGame(), config);
        } catch (Throwable error) {
            showStartupFailure(error);
        }
    }
}
