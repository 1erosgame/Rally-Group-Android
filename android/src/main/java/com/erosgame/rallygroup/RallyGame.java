package com.erosgame.rallygroup;

import com.badlogic.gdx.ApplicationAdapter;
import com.badlogic.gdx.Gdx;
import com.badlogic.gdx.Input;
import com.badlogic.gdx.graphics.Color;
import com.badlogic.gdx.graphics.GL20;
import com.badlogic.gdx.graphics.PerspectiveCamera;
import com.badlogic.gdx.graphics.VertexAttributes;
import com.badlogic.gdx.graphics.g2d.BitmapFont;
import com.badlogic.gdx.graphics.g2d.SpriteBatch;
import com.badlogic.gdx.graphics.g3d.Environment;
import com.badlogic.gdx.graphics.g3d.Model;
import com.badlogic.gdx.graphics.g3d.ModelBatch;
import com.badlogic.gdx.graphics.g3d.ModelInstance;
import com.badlogic.gdx.graphics.g3d.attributes.ColorAttribute;
import com.badlogic.gdx.graphics.g3d.environment.DirectionalLight;
import com.badlogic.gdx.graphics.g3d.utils.ModelBuilder;
import com.badlogic.gdx.math.MathUtils;
import com.badlogic.gdx.math.Vector3;
import com.badlogic.gdx.utils.Array;

public class RallyGame extends ApplicationAdapter {
    private PerspectiveCamera camera;
    private ModelBatch modelBatch;
    private Environment environment;
    private SpriteBatch hudBatch;
    private BitmapFont font;
    private final Array<ModelInstance> scenery = new Array<>();
    private final Vector3 carPosition = new Vector3(0, 0.55f, 5);
    private float heading = 0f, speed = 0f, steer = 0f;
    private Model carBody, cabin, wheel, ground, road, mountain, rock;
    private ModelInstance bodyInstance, cabinInstance;
    private final Array<ModelInstance> wheels = new Array<>();
    private boolean gas, brake, left, right;
    private String startupError;

    @Override public void create() {
        hudBatch = new SpriteBatch();
        font = new BitmapFont();
        try {
            createScene();
        } catch (Throwable t) {
            startupError = t.getClass().getSimpleName() + ": " + String.valueOf(t.getMessage());
            Gdx.app.error("RALLY GROUP", "Falló el inicio de la escena 3D", t);
        }
    }

    private void createScene() {
        modelBatch = new ModelBatch();
        camera = new PerspectiveCamera(67, Gdx.graphics.getWidth(), Gdx.graphics.getHeight());
        camera.near = 0.1f; camera.far = 500f;
        environment = new Environment();
        environment.set(new ColorAttribute(ColorAttribute.AmbientLight, 0.72f, 0.70f, 0.64f, 1f));
        environment.add(new DirectionalLight().set(0.95f, 0.88f, 0.76f, -0.5f, -1f, -0.35f));
        ModelBuilder mb = new ModelBuilder();
        ground = mb.createBox(220, 0.5f, 280, mat(new Color(0.39f,0.31f,0.22f,1f)), VertexAttributes.Usage.Position|VertexAttributes.Usage.Normal);
        road = mb.createBox(11, 0.12f, 260, mat(new Color(0.56f,0.47f,0.35f,1f)), VertexAttributes.Usage.Position|VertexAttributes.Usage.Normal);
        mountain = mb.createSphere(1,1,1,12,8,mat(new Color(0.43f,0.36f,0.29f,1f)),VertexAttributes.Usage.Position|VertexAttributes.Usage.Normal);
        rock = mb.createBox(1.2f,0.6f,1.3f,mat(new Color(0.30f,0.27f,0.22f,1f)),VertexAttributes.Usage.Position|VertexAttributes.Usage.Normal);
        scenery.add(new ModelInstance(ground,0,-0.35f,-105));
        scenery.add(new ModelInstance(road,0,-0.02f,-105));
        for(int i=0;i<10;i++){
            float z=-i*27f-15f;
            ModelInstance a=new ModelInstance(mountain,-45,8+(i%3)*2,z); a.transform.scale(25,15+(i%3)*3,35); scenery.add(a);
            ModelInstance b=new ModelInstance(mountain,45,10,z-8); b.transform.scale(27,18,38); scenery.add(b);
        }
        for(int i=0;i<35;i++) for(int side=-1;side<=1;side+=2) scenery.add(new ModelInstance(rock,side*(7.5f+(i%3)),0.05f,-i*6f-8));
        carBody=mb.createBox(1.9f,0.62f,3.8f,mat(new Color(0.78f,0.045f,0.035f,1f)),VertexAttributes.Usage.Position|VertexAttributes.Usage.Normal);
        cabin=mb.createBox(1.42f,0.62f,1.72f,mat(new Color(0.10f,0.14f,0.16f,1f)),VertexAttributes.Usage.Position|VertexAttributes.Usage.Normal);
        wheel=mb.createCylinder(0.72f,0.34f,0.72f,16,mat(Color.BLACK),VertexAttributes.Usage.Position|VertexAttributes.Usage.Normal);
        bodyInstance=new ModelInstance(carBody); cabinInstance=new ModelInstance(cabin);
        for(int i=0;i<4;i++) wheels.add(new ModelInstance(wheel));
    }
    private com.badlogic.gdx.graphics.g3d.Material mat(Color c){ return new com.badlogic.gdx.graphics.g3d.Material(ColorAttribute.createDiffuse(c)); }
    @Override public void render() {
        if (startupError != null) {
            Gdx.gl.glViewport(0, 0, Gdx.graphics.getWidth(), Gdx.graphics.getHeight());
            Gdx.gl.glClearColor(0.06f, 0.06f, 0.07f, 1f);
            Gdx.gl.glClear(GL20.GL_COLOR_BUFFER_BIT);
            hudBatch.begin();
            font.setColor(Color.WHITE);
            font.getData().setScale(1.1f);
            font.draw(hudBatch, "RALLY GROUP - ERROR DE INICIO", 24, Gdx.graphics.getHeight() - 35);
            font.getData().setScale(0.8f);
            font.draw(hudBatch, startupError, 24, Gdx.graphics.getHeight() - 75, Gdx.graphics.getWidth() - 48, 1, true);
            hudBatch.end();
            return;
        }
        float dt=Math.min(Gdx.graphics.getDeltaTime(),0.04f); readControls();
        if(gas) speed=Math.min(34f,speed+17f*dt); else if(brake) speed=Math.max(-8f,speed-27f*dt); else speed=MathUtils.lerp(speed,0,2.0f*dt);
        steer=MathUtils.lerp(steer,(right?1:0)-(left?1:0),Math.min(1,5f*dt));
        heading += steer*Math.min(1,Math.abs(speed)/7f)*1.35f*dt;
        carPosition.x += MathUtils.sin(heading)*speed*dt; carPosition.z -= MathUtils.cos(heading)*speed*dt;
        carPosition.x=MathUtils.clamp(carPosition.x,-4.0f,4.0f);
        updateCar();
        camera.position.set(carPosition).add(MathUtils.sin(heading)*8f,4.2f,MathUtils.cos(heading)*8f);
        camera.lookAt(carPosition.x,carPosition.y+0.8f,carPosition.z-5f); camera.up.set(Vector3.Y); camera.update();
        Gdx.gl.glViewport(0,0,Gdx.graphics.getWidth(),Gdx.graphics.getHeight());
        Gdx.gl.glClearColor(0.48f,0.62f,0.72f,1); Gdx.gl.glClear(GL20.GL_COLOR_BUFFER_BIT|GL20.GL_DEPTH_BUFFER_BIT); Gdx.gl.glEnable(GL20.GL_DEPTH_TEST);
        modelBatch.begin(camera); for(ModelInstance m:scenery) modelBatch.render(m,environment); modelBatch.render(bodyInstance,environment); modelBatch.render(cabinInstance,environment); for(ModelInstance w:wheels) modelBatch.render(w,environment); modelBatch.end();
        drawHud();
    }
    private void updateCar(){
        bodyInstance.transform.setToTranslation(carPosition).rotate(Vector3.Y,heading*MathUtils.radiansToDegrees);
        cabinInstance.transform.setToTranslation(carPosition.x,carPosition.y+0.55f,carPosition.z-0.2f).rotate(Vector3.Y,heading*MathUtils.radiansToDegrees);
        float[][] p={{-0.92f,0.05f,-1.25f},{0.92f,0.05f,-1.25f},{-0.92f,0.05f,1.25f},{0.92f,0.05f,1.25f}};
        for(int i=0;i<4;i++){ Vector3 v=new Vector3(p[i][0],p[i][1],p[i][2]).rotate(Vector3.Y,heading*MathUtils.radiansToDegrees).add(carPosition); wheels.get(i).transform.setToTranslation(v).rotate(Vector3.Z,90).rotate(Vector3.Y,heading*MathUtils.radiansToDegrees); }
    }
    private void readControls(){
        gas=brake=left=right=false;
        if(Gdx.input.isTouched()){
            float x=Gdx.input.getX(), y=Gdx.graphics.getHeight()-Gdx.input.getY(), w=Gdx.graphics.getWidth(), h=Gdx.graphics.getHeight();
            if(x<w*0.34f){ if(x<w*0.17f) left=true; else right=true; }
            else if(x>w*0.78f){ if(y>h*0.58f) gas=true; else brake=true; }
        }
        if(Gdx.input.isKeyPressed(Input.Keys.UP)||Gdx.input.isKeyPressed(Input.Keys.W)) gas=true;
        if(Gdx.input.isKeyPressed(Input.Keys.DOWN)||Gdx.input.isKeyPressed(Input.Keys.S)) brake=true;
        if(Gdx.input.isKeyPressed(Input.Keys.LEFT)||Gdx.input.isKeyPressed(Input.Keys.A)) left=true;
        if(Gdx.input.isKeyPressed(Input.Keys.RIGHT)||Gdx.input.isKeyPressed(Input.Keys.D)) right=true;
    }
    private void drawHud(){
        hudBatch.begin(); font.getData().setScale(1.35f); font.setColor(Color.WHITE); font.draw(hudBatch,"RALLY GROUP  |  ARGENTINA - CORDOBA",22,Gdx.graphics.getHeight()-22);
        font.getData().setScale(1f); font.setColor(new Color(1f,0.88f,0.66f,1)); font.draw(hudBatch,"EL CONDOR  •  ETAPA DE RIPIO",22,Gdx.graphics.getHeight()-48);
        font.setColor(Color.WHITE); font.draw(hudBatch,"◀ IZQ       DER ▶",25,58); font.draw(hudBatch,"FRENO",Gdx.graphics.getWidth()-185,58); font.draw(hudBatch,"GAS",Gdx.graphics.getWidth()-95,58);
        font.getData().setScale(1.2f); font.draw(hudBatch,String.format(java.util.Locale.US,"%.0f km/h",Math.abs(speed)*3.6f),Gdx.graphics.getWidth()-150,Gdx.graphics.getHeight()-24); hudBatch.end();
    }
    @Override public void resize(int width,int height){ if(camera!=null){ camera.viewportWidth=width; camera.viewportHeight=height; camera.update(); } }
    @Override public void dispose(){ modelBatch.dispose(); hudBatch.dispose(); font.dispose(); carBody.dispose(); cabin.dispose(); wheel.dispose(); ground.dispose(); road.dispose(); mountain.dispose(); rock.dispose(); }
}
